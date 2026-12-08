class MovimentacaoEstoqueModel {
  final int? id;
  final int produtoId;
  final String? produtoNome;
  final String? codigoInterno;
  final String? unidadeMedida;
  final int colaboradorId;
  final String? colaboradorNome;
  final int? fornecedorId;
  final String? fornecedorNome;
  final int? maquinaId;
  final String tipoMovimentacao;
  final String motivo;
  final double quantidade;
  final double custoUnitario;
  final String? documentoReferencia;
  final DateTime? criadoEm;

  const MovimentacaoEstoqueModel({
    this.id,
    required this.produtoId,
    this.produtoNome,
    this.codigoInterno,
    this.unidadeMedida,
    required this.colaboradorId,
    this.colaboradorNome,
    this.fornecedorId,
    this.fornecedorNome,
    this.maquinaId,
    this.tipoMovimentacao = 'entrada',
    required this.motivo,
    required this.quantidade,
    this.custoUnitario = 0.0,
    this.documentoReferencia,
    this.criadoEm,
  });

  double get valorTotal => quantidade * custoUnitario;

  factory MovimentacaoEstoqueModel.fromMap(Map<String, dynamic> map) {
    final prodMap = map['produtos'] as Map<String, dynamic>?;
    final fornMap = map['fornecedores'] as Map<String, dynamic>?;
    final colabMap = map['colaboradores'] as Map<String, dynamic>?;

    return MovimentacaoEstoqueModel(
      id: map['id'] as int?,
      produtoId: (map['produto_id'] as num?)?.toInt() ?? 0,
      produtoNome: prodMap?['nome']?.toString().toLowerCase(),
      codigoInterno: prodMap?['codigo_interno']?.toString().toLowerCase(),
      unidadeMedida: prodMap?['unidade_medida']?.toString().toLowerCase(),
      colaboradorId: (map['colaborador_id'] as num?)?.toInt() ?? 0,
      colaboradorNome: colabMap?['nome_completo']?.toString().toLowerCase(),
      fornecedorId: (map['fornecedor_id'] as num?)?.toInt(),
      fornecedorNome: fornMap?['razao_social']?.toString().toLowerCase(),
      maquinaId: (map['maquina_id'] as num?)?.toInt(),
      tipoMovimentacao:
          (map['tipo_movimentacao'] ?? 'entrada').toString().toLowerCase(),
      motivo: (map['motivo'] ?? '').toString().toLowerCase(),
      quantidade: (map['quantidade'] as num?)?.toDouble() ?? 0.0,
      custoUnitario: (map['custo_unitario'] as num?)?.toDouble() ?? 0.0,
      documentoReferencia:
          map['documento_referencia']?.toString().toLowerCase(),
      criadoEm: map['criado_em'] != null
          ? DateTime.tryParse(map['criado_em'].toString())
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    final docLimpo = documentoReferencia?.trim().toLowerCase();
    return {
      'produto_id': produtoId,
      'colaborador_id': colaboradorId,
      'fornecedor_id': fornecedorId,
      'maquina_id': maquinaId,
      'tipo_movimentacao': tipoMovimentacao.trim().toLowerCase(),
      'motivo': motivo.trim().toLowerCase(),
      'quantidade': quantidade,
      'custo_unitario': custoUnitario,
      'documento_referencia': (docLimpo == null || docLimpo.isEmpty) ? null : docLimpo,
    };
  }
}