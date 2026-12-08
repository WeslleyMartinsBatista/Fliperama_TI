import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ColaboradorModel.dart';

class EstornoVendaService {
  final SupabaseClient _client;

  EstornoVendaService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  bool podeEstornarVenda(ColaboradorModel? colaborador) {
    final perfil = (colaborador?.perfilNome ?? '').trim().toLowerCase();
    return perfil == 'gerente' || perfil == 'administrador';
  }

  Future<List<Map<String, dynamic>>> listarVendasParaEstorno({
    int? caixaId,
    int limite = 40,
  }) async {
    var query = _client.from('vendas').select('''
          id,
          caixa_id,
          operador_id,
          subtotal,
          desconto,
          valor_total,
          troco,
          status,
          criado_em,
          colaboradores ( id, nome_completo ),
          pagamentos_venda ( id, forma_pagamento, valor ),
          itens_venda (
            id,
            produto_id,
            quantidade,
            preco_unitario,
            subtotal_item,
            produtos ( id, codigo_interno, nome, unidade_medida, preco_custo, saldo_atual )
          )
        ''');

    if (caixaId != null && caixaId > 0) {
      query = query.eq('caixa_id', caixaId);
    }

    final rows = await query.order('criado_em', ascending: false).limit(limite);

    return (rows as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> cancelarEstornarVenda({
    required ColaboradorModel colaborador,
    required int vendaId,
    required String justificativa,
  }) async {
    if (!podeEstornarVenda(colaborador)) {
      throw Exception(
        'Acesso negado: apenas Gerente ou Administrador podem estornar vendas.',
      );
    }

    if (colaborador.id == null || colaborador.id! <= 0) {
      throw Exception('Colaborador autenticado inválido.');
    }

    final motivoLimpo = justificativa.trim();
    if (motivoLimpo.isEmpty) {
      throw Exception('Informe a justificativa para o cancelamento/estorno.');
    }

    final vendaRow = await _client
        .from('vendas')
        .select('id, caixa_id, valor_total, status')
        .eq('id', vendaId)
        .single();

    final statusAtual = (vendaRow['status'] ?? '').toString().toLowerCase();
    if (statusAtual == 'cancelada' || statusAtual == 'estornada') {
      throw Exception('Esta venda já foi cancelada/estornada anteriormente.');
    }

    final caixaId = (vendaRow['caixa_id'] as num?)?.toInt();
    final valorTotal = (vendaRow['valor_total'] as num?)?.toDouble() ?? 0.0;

    final itensRows = await _client
        .from('itens_venda')
        .select('''
          produto_id,
          quantidade,
          produtos ( id, saldo_atual, preco_custo )
        ''')
        .eq('venda_id', vendaId);

    for (final rawItem in (itensRows as List)) {
      final item = Map<String, dynamic>.from(rawItem);
      final produtoId = (item['produto_id'] as num?)?.toInt();
      final qtd = (item['quantidade'] as num?)?.toDouble() ?? 0.0;
      if (produtoId == null || qtd <= 0) continue;

      final prodMap = item['produtos'] as Map<String, dynamic>?;
      final saldoAtual = (prodMap?['saldo_atual'] as num?)?.toDouble() ?? 0.0;
      final custoUnit = (prodMap?['preco_custo'] as num?)?.toDouble() ?? 0.0;

      await _client
          .from('produtos')
          .update({'saldo_atual': saldoAtual + qtd})
          .eq('id', produtoId);

      await _client.from('movimentacoes_estoque').insert({
        'produto_id': produtoId,
        'colaborador_id': colaborador.id!,
        'tipo_movimentacao': 'entrada',
        'motivo': 'estorno venda pdv',
        'quantidade': qtd,
        'custo_unitario': custoUnit,
        'documento_referencia': 'estorno-venda-$vendaId',
      });
    }

    final pagRows = await _client
        .from('pagamentos_venda')
        .select('forma_pagamento, valor')
        .eq('venda_id', vendaId);

    final formas = (pagRows as List)
        .map((p) => Map<String, dynamic>.from(p))
        .toList();

    if (caixaId != null && caixaId > 0) {
      if (formas.isNotEmpty) {
        for (final pag in formas) {
          final forma = (pag['forma_pagamento'] ?? 'dinheiro').toString();
          final valorPag = (pag['valor'] as num?)?.toDouble() ?? 0.0;
          if (valorPag <= 0) continue;

          await _client.from('movimentacoes_caixa').insert({
            'caixa_id': caixaId,
            'colaborador_id': colaborador.id!,
            'venda_id': vendaId,
            'tipo_lancamento': 'estorno_venda',
            'forma_pagamento': forma,
            'valor': valorPag,
            'justificativa': 'estorno venda #$vendaId: $motivoLimpo',
          });
        }
      } else if (valorTotal > 0) {
        await _client.from('movimentacoes_caixa').insert({
          'caixa_id': caixaId,
          'colaborador_id': colaborador.id!,
          'venda_id': vendaId,
          'tipo_lancamento': 'estorno_venda',
          'forma_pagamento': 'dinheiro',
          'valor': valorTotal,
          'justificativa': 'estorno venda #$vendaId: $motivoLimpo',
        });
      }
    }

    await _client
        .from('vendas')
        .update({'status': 'cancelada'})
        .eq('id', vendaId);
  }
}