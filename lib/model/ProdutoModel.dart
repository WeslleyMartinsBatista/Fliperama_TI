class CategoriaProdutoModel {
  final int id;
  final String nome;

  const CategoriaProdutoModel({
    required this.id,
    required this.nome,
  });

  factory CategoriaProdutoModel.fromMap(Map<String, dynamic> map) {
    return CategoriaProdutoModel(
      id: (map['id'] as num).toInt(),
      nome: (map['nome'] ?? '').toString().toLowerCase(),
    );
  }
}

class ProdutoModel {
  final int? id;
  final int categoriaId;
  final String? categoriaNome;
  final String codigoInterno;
  final String nome;
  final String unidadeMedida;
  final double precoCusto;
  final double precoVenda;
  final double saldoAtual;
  final double estoqueMinimo;
  final String situacao;

  const ProdutoModel({
    this.id,
    required this.categoriaId,
    this.categoriaNome,
    required this.codigoInterno,
    required this.nome,
    required this.unidadeMedida,
    this.precoCusto = 0.0,
    this.precoVenda = 0.0,
    this.saldoAtual = 0.0,
    this.estoqueMinimo = 0.0,
    this.situacao = 'ativo',
  });

  bool get isAtivo => situacao.toLowerCase() == 'ativo';
  bool get abaixoEstoqueMinimo => saldoAtual <= estoqueMinimo;

  factory ProdutoModel.fromMap(Map<String, dynamic> map) {
    final catMap = map['categorias_produto'] as Map<String, dynamic>?;
    return ProdutoModel(
      id: map['id'] as int?,
      categoriaId: (map['categoria_id'] as num?)?.toInt() ?? 0,
      categoriaNome: catMap?['nome']?.toString().toLowerCase(),
      codigoInterno: (map['codigo_interno'] ?? '').toString().toLowerCase(),
      nome: (map['nome'] ?? '').toString().toLowerCase(),
      unidadeMedida: (map['unidade_medida'] ?? 'un').toString().toLowerCase(),
      precoCusto: (map['preco_custo'] as num?)?.toDouble() ?? 0.0,
      precoVenda: (map['preco_venda'] as num?)?.toDouble() ?? 0.0,
      saldoAtual: (map['saldo_atual'] as num?)?.toDouble() ?? 0.0,
      estoqueMinimo: (map['estoque_minimo'] as num?)?.toDouble() ?? 0.0,
      situacao: (map['situacao'] ?? 'ativo').toString().toLowerCase(),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'categoria_id': categoriaId,
      'codigo_interno': codigoInterno.trim().toLowerCase(),
      'nome': nome.trim().toLowerCase(),
      'unidade_medida': unidadeMedida.trim().toLowerCase(),
      'preco_custo': precoCusto,
      'preco_venda': precoVenda,
      'saldo_atual': saldoAtual,
      'estoque_minimo': estoqueMinimo,
      'situacao': situacao.trim().toLowerCase(),
    };
  }
}