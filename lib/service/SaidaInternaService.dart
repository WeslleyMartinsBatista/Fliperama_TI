import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ColaboradorModel.dart';
import '../model/ProdutoModel.dart';

class SaidaInternaService {
  final SupabaseClient _client;

  SaidaInternaService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const List<String> motivosPermitidos = [
    'manutencao de maquina',
    'uso interno',
    'perda / avaria',
    'brinde / cortesia',
  ];

  bool podeRegistrarSaidaInterna(ColaboradorModel? colaborador) {
    final perfil = (colaborador?.perfilNome ?? '').trim().toLowerCase();
    return perfil == 'gerente' || perfil == 'tecnico';
  }

  Future<List<ProdutoModel>> listarProdutosAtivos() async {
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
        .order('nome', ascending: true);

    return (rows as List)
        .map((e) => ProdutoModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> listarSaidasInternasRecentes({
    int limite = 30,
  }) async {
    final rows = await _client
        .from('movimentacoes_estoque')
        .select('''
          id,
          tipo_movimentacao,
          motivo,
          quantidade,
          custo_unitario,
          documento_referencia,
          criado_em,
          produtos ( id, codigo_interno, nome, unidade_medida ),
          colaboradores ( id, nome_completo )
        ''')
        .eq('tipo_movimentacao', 'saida')
        .neq('motivo', 'venda pdv')
        .order('criado_em', ascending: false)
        .limit(limite);

    return (rows as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> registrarSaidaInterna({
    required ColaboradorModel colaborador,
    required int produtoId,
    required String motivo,
    required double quantidade,
    String? documentoReferencia,
  }) async {
    if (!podeRegistrarSaidaInterna(colaborador)) {
      throw Exception(
        'Acesso negado: apenas Gerente ou Técnico podem registrar saídas internas e manutenção.',
      );
    }

    if (colaborador.id == null || colaborador.id! <= 0) {
      throw Exception('Colaborador autenticado inválido.');
    }

    if (quantidade <= 0) {
      throw Exception('A quantidade da saída deve ser maior que zero.');
    }

    final motivoNormalizado = motivo.trim().toLowerCase();
    if (motivoNormalizado.isEmpty) {
      throw Exception('Informe o motivo da saída interna.');
    }

    final prodRow = await _client
        .from('produtos')
        .select('id, nome, saldo_atual, preco_custo, unidade_medida, situacao')
        .eq('id', produtoId)
        .single();

    final situacao = (prodRow['situacao'] ?? 'ativo').toString().toLowerCase();
    if (situacao != 'ativo') {
      throw Exception('Não é possível movimentar um produto inativo.');
    }

    final saldoAtual = (prodRow['saldo_atual'] as num?)?.toDouble() ?? 0.0;
    final precoCusto = (prodRow['preco_custo'] as num?)?.toDouble() ?? 0.0;
    final nomeProduto = (prodRow['nome'] ?? 'produto').toString();
    final unidade = (prodRow['unidade_medida'] ?? 'un').toString();

    if (saldoAtual < quantidade) {
      throw Exception(
        'Saldo insuficiente para "$nomeProduto": disponível ${saldoAtual.toStringAsFixed(0)} $unidade.',
      );
    }

    final novoSaldo = saldoAtual - quantidade;
    final docRef = (documentoReferencia ?? '').trim().toLowerCase();

    await _client
        .from('produtos')
        .update({'saldo_atual': novoSaldo})
        .eq('id', produtoId);

    await _client.from('movimentacoes_estoque').insert({
      'produto_id': produtoId,
      'colaborador_id': colaborador.id!,
      'tipo_movimentacao': 'saida',
      'motivo': motivoNormalizado,
      'quantidade': quantidade,
      'custo_unitario': precoCusto,
      'documento_referencia': docRef.isEmpty ? null : docRef,
    });
  }
}