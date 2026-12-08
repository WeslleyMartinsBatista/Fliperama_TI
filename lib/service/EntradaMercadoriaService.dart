import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/FornecedorModel.dart';
import '../model/MovimentacaoEstoqueModel.dart';
import '../model/ProdutoModel.dart';

class EntradaMercadoriaService {
  final SupabaseClient _client;

  EntradaMercadoriaService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _selectMovimentacao = '''
    id,
    produto_id,
    colaborador_id,
    fornecedor_id,
    maquina_id,
    tipo_movimentacao,
    motivo,
    quantidade,
    custo_unitario,
    documento_referencia,
    criado_em,
    produtos ( id, nome, codigo_interno, unidade_medida, saldo_atual, preco_custo ),
    fornecedores ( id, razao_social ),
    colaboradores ( id, nome_completo )
  ''';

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

  Future<List<FornecedorModel>> listarFornecedoresAtivos() async {
    final rows = await _client
        .from('fornecedores')
        .select('*')
        .eq('situacao', 'ativo')
        .order('razao_social', ascending: true);

    return (rows as List)
        .map((e) => FornecedorModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<MovimentacaoEstoqueModel>> listarEntradas() async {
    final rows = await _client
        .from('movimentacoes_estoque')
        .select(_selectMovimentacao)
        .eq('tipo_movimentacao', 'entrada')
        .order('criado_em', ascending: false);

    return (rows as List)
        .map((e) => MovimentacaoEstoqueModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<MovimentacaoEstoqueModel> registrarEntrada({
    required MovimentacaoEstoqueModel entrada,
    required ProdutoModel produtoAtual,
    bool atualizarPrecoCusto = true,
  }) async {
    final created = await _client
        .from('movimentacoes_estoque')
        .insert(entrada.toInsertMap())
        .select(_selectMovimentacao)
        .single();

    final novoSaldo = produtoAtual.saldoAtual + entrada.quantidade;
    final updatePayload = <String, dynamic>{
      'saldo_atual': novoSaldo,
    };

    if (atualizarPrecoCusto && entrada.custoUnitario > 0) {
      updatePayload['preco_custo'] = entrada.custoUnitario;
    }

    await _client
        .from('produtos')
        .update(updatePayload)
        .eq('id', produtoAtual.id!);

    return MovimentacaoEstoqueModel.fromMap(Map<String, dynamic>.from(created));
  }
}