class ColaboradorModel {
  final int? id;
  final int perfilId;
  final String perfilNome;
  final String nomeCompleto;
  final String? cpf;
  final String login;
  final String senhaHash;
  final String cargo;
  final String? telefone;
  final String email;
  final DateTime? dataAdmissao;
  final double salarioBase;
  final String status;

  const ColaboradorModel({
    this.id,
    required this.perfilId,
    this.perfilNome = '',
    required this.nomeCompleto,
    this.cpf,
    required this.login,
    required this.senhaHash,
    required this.cargo,
    this.telefone,
    required this.email,
    this.dataAdmissao,
    this.salarioBase = 0.0,
    this.status = 'ativo',
  });

  bool get isAtivo => status.toLowerCase() == 'ativo';

  factory ColaboradorModel.fromMap(Map<String, dynamic> map) {
    final perfilMap = map['perfis_acesso'] as Map<String, dynamic>?;

    return ColaboradorModel(
      id: map['id'] as int?,
      perfilId: (map['perfil_id'] as num?)?.toInt() ?? 4,
      perfilNome: (perfilMap?['nome'] as String? ?? '').toLowerCase(),
      nomeCompleto: map['nome_completo'] as String? ?? '',
      cpf: map['cpf'] as String?,
      login: (map['login'] as String? ?? '').toLowerCase(),
      senhaHash: map['senha_hash'] as String? ?? '',
      cargo: map['cargo'] as String? ?? '',
      telefone: map['telefone'] as String?,
      email: map['email'] as String? ?? '',
      dataAdmissao: map['data_admissao'] != null
          ? DateTime.tryParse(map['data_admissao'].toString())
          : null,
      salarioBase: (map['salario_base'] as num?)?.toDouble() ?? 0.0,
      status: (map['status'] as String? ?? 'ativo').toLowerCase(),
    );
  }

  Map<String, dynamic> toInsertMap({bool includePassword = true}) {
    final dataRef = dataAdmissao ?? DateTime.now();
    final isoDate =
        '${dataRef.year.toString().padLeft(4, '0')}-${dataRef.month.toString().padLeft(2, '0')}-${dataRef.day.toString().padLeft(2, '0')}';

    final map = <String, dynamic>{
      'perfil_id': perfilId,
      'nome_completo': nomeCompleto.trim().toLowerCase(),
      'cpf': (cpf ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
      'login': login.trim().toLowerCase(),
      'cargo': cargo.trim().toLowerCase(),
      'telefone': (telefone != null && telefone!.trim().isNotEmpty)
          ? telefone!.trim()
          : null,
      'email': email.trim().toLowerCase(),
      'data_admissao': isoDate,
      'salario_base': salarioBase,
      'status': status.trim().toLowerCase(),
    };

    if (includePassword && senhaHash.trim().isNotEmpty) {
      map['senha_hash'] = senhaHash.trim();
    }

    return map;
  }
}