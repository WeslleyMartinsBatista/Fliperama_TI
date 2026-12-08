import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ProdutoModel.dart';
import '../model/VendaPdvModel.dart';

class PdvService {
  final SupabaseClient _client;

  PdvService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<CaixaSessaoModel?> buscarCaixaAberto(int operadorId) async {
    final rows = await _client
        .from('caixas')
        .select('id, operador_id, aberto_em, saldo_inicial, status')
        .eq('operador_id', operadorId)
        .eq('status', 'aberto')
        .order('aberto_em', ascending: false)
        .limit(1);

    final list = rows as List;
    if (list.isEmpty) return null;
    return CaixaSessaoModel.fromMap(Map<String, dynamic>.from(list.first));
  }

  Future<CaixaSessaoModel> abrirCaixa({
    required int operadorId,
    required double saldoInicial,
  }) async {
    final created = await _client
        .from('caixas')
        .insert({
          'operador_id': operadorId,
          'saldo_inicial': saldoInicial,
          'status': 'aberto',
        })
        .select('id, operador_id, aberto_em, saldo_inicial, status')
        .single();

    return CaixaSessaoModel.fromMap(Map<String, dynamic>.from(created));
  }

  Future<List<ProdutoModel>> listarProdutosVenda() async {
    final rows = await _client
        .from('produtos')
        .select('''
          id,
          categoria_id,
          codigo_interno,
          nome,
          unidade_medida,
          preco_custo,
          preco_venda,
          saldo_atual,
          estoque_minimo,
          situacao,
          categorias_produto ( id, nome )
        ''')
        .eq('situacao', 'ativo')
        .gt('preco_venda', 0)
        .order('nome', ascending: true);

    return (rows as List)
        .map((e) => ProdutoModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<int> registrarVenda({
    required int caixaId,
    required int operadorId,
    required List<ItemCarrinhoPdv> itens,
    required double subtotal,
    required double desconto,
    required double valorTotal,
    required double valorRecebido,
    required double troco,
    required String formaPagamento,
  }) async {
    final formaLower = formaPagamento.trim().toLowerCase();

    final vendaCriada = await _client
        .from('vendas')
        .insert({
          'caixa_id': caixaId,
          'operador_id': operadorId,
          'subtotal': subtotal,
          'desconto': desconto,
          'valor_total': valorTotal,
          'troco': troco,
          'status': 'concluida',
        })
        .select('id')
        .single();

    final vendaId = (vendaCriada['id'] as num).toInt();

    final itensPayload = itens
        .map(
          (item) => {
            'venda_id': vendaId,
            'produto_id': item.produto.id!,
            'quantidade': item.quantidade,
            'preco_unitario': item.precoUnitario,
            'subtotal_item': item.subtotal,
          },
        )
        .toList();

    await _client.from('itens_venda').insert(itensPayload);

    await _client.from('pagamentos_venda').insert({
      'venda_id': vendaId,
      'forma_pagamento': formaLower,
      'valor': valorTotal,
    });

    await _client.from('movimentacoes_caixa').insert({
      'caixa_id': caixaId,
      'colaborador_id': operadorId,
      'venda_id': vendaId,
      'tipo_lancamento': 'entrada_venda',
      'forma_pagamento': formaLower,
      'valor': valorTotal,
      'justificativa': 'venda pdv #$vendaId',
    });

    for (final item in itens) {
      final prod = item.produto;
      final atualRow = await _client
          .from('produtos')
          .select('saldo_atual, nome')
          .eq('id', prod.id!)
          .single();

      final saldoBanco = (atualRow['saldo_atual'] as num?)?.toDouble() ?? 0.0;
      if (saldoBanco < item.quantidade) {
        throw Exception(
          'Saldo insuficiente no estoque para "${atualRow['nome']}" (disponível: $saldoBanco).',
        );
      }

      final novoSaldo = saldoBanco - item.quantidade;

      await _client
          .from('produtos')
          .update({'saldo_atual': novoSaldo})
          .eq('id', prod.id!);

      await _client.from('movimentacoes_estoque').insert({
        'produto_id': prod.id!,
        'colaborador_id': operadorId,
        'tipo_movimentacao': 'saida',
        'motivo': 'venda pdv',
        'quantidade': item.quantidade,
        'custo_unitario': prod.precoCusto,
        'documento_referencia': 'venda-$vendaId',
      });
    }

    return vendaId;
  }

  Future<void> fecharCaixa(int caixaId) async {
    await _client
        .from('caixas')
        .update({
          'status': 'fechado',
          'fechado_em': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', caixaId);
  }
}