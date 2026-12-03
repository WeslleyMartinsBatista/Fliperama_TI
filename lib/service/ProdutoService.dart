import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ProdutoModel.dart';

class ProdutoService {
  final SupabaseClient _client;

  ProdutoService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _table = 'produtos';
  static const String _selectWithCategoria = '''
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
  ''';

  Future<List<CategoriaProdutoModel>> listarCategorias() async {
    final rows = await _client
        .from('categorias_produto')
        .select('id, nome')
        .order('id', ascending: true);

    return (rows as List)
        .map((e) => CategoriaProdutoModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ProdutoModel>> listarProdutos() async {
    final rows = await _client
        .from(_table)
        .select(_selectWithCategoria)
        .order('id', ascending: true);

    return (rows as List)
        .map((e) => ProdutoModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ProdutoModel> criarProduto(ProdutoModel produto) async {
    final created = await _client
        .from(_table)
        .insert(produto.toInsertMap())
        .select(_selectWithCategoria)
        .single();

    return ProdutoModel.fromMap(Map<String, dynamic>.from(created));
  }

  Future<ProdutoModel> atualizarProduto(ProdutoModel produto) async {
    if (produto.id == null) {
      throw ArgumentError('ID do produto é obrigatório para atualização.');
    }

    final updated = await _client
        .from(_table)
        .update(produto.toInsertMap())
        .eq('id', produto.id!)
        .select(_selectWithCategoria)
        .single();

    return ProdutoModel.fromMap(Map<String, dynamic>.from(updated));
  }

  Future<ProdutoModel> alterarSituacao(int id, String novaSituacao) async {
    final updated = await _client
        .from(_table)
        .update({'situacao': novaSituacao.trim().toLowerCase()})
        .eq('id', id)
        .select(_selectWithCategoria)
        .single();

    return ProdutoModel.fromMap(Map<String, dynamic>.from(updated));
  }
}