class FornecedorModel {
  final int? id;
  final String razaoSocial;
  final String documentoFiscal;
  final String? contato;
  final String? telefone;
  final String? email;
  final String? categoriaFornecimento;
  final String situacao;

  const FornecedorModel({
    this.id,
    required this.razaoSocial,
    required this.documentoFiscal,
    this.contato,
    this.telefone,
    this.email,
    this.categoriaFornecimento,
    this.situacao = 'ativo',
  });

  bool get isAtivo => situacao.toLowerCase() == 'ativo';

  factory FornecedorModel.fromMap(Map<String, dynamic> map) {
    return FornecedorModel(
      id: map['id'] as int?,
      razaoSocial: (map['razao_social'] ?? '').toString(),
      documentoFiscal: (map['documento_fiscal'] ?? '').toString(),
      contato: map['contato']?.toString(),
      telefone: map['telefone']?.toString(),
      email: map['email']?.toString(),
      categoriaFornecimento: map['categoria_fornecimento']?.toString(),
      situacao: (map['situacao'] ?? 'ativo').toString(),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'razao_social': razaoSocial.trim().toLowerCase(),
      'documento_fiscal': _normalizeDoc(documentoFiscal),
      'contato': _nullIfEmpty(contato)?.toLowerCase(),
      'telefone': _nullIfEmpty(telefone),
      'email': _nullIfEmpty(email)?.toLowerCase(),
      'categoria_fornecimento':
          _nullIfEmpty(categoriaFornecimento)?.toLowerCase(),
      'situacao': situacao.trim().toLowerCase(),
    };
  }

  static String _normalizeDoc(String value) =>
      value.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

  static String? _nullIfEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  FornecedorModel copyWith({
    int? id,
    String? razaoSocial,
    String? documentoFiscal,
    String? contato,
    String? telefone,
    String? email,
    String? categoriaFornecimento,
    String? situacao,
  }) {
    return FornecedorModel(
      id: id ?? this.id,
      razaoSocial: razaoSocial ?? this.razaoSocial,
      documentoFiscal: documentoFiscal ?? this.documentoFiscal,
      contato: contato ?? this.contato,
      telefone: telefone ?? this.telefone,
      email: email ?? this.email,
      categoriaFornecimento:
          categoriaFornecimento ?? this.categoriaFornecimento,
      situacao: situacao ?? this.situacao,
    );
  }
}