class MaquinaArcadeModel {
  final int? id;
  final String nomeJogo;
  final String numeroPatrimonio;
  final DateTime dataAquisicao;
  final String statusOperacional;

  const MaquinaArcadeModel({
    this.id,
    required this.nomeJogo,
    required this.numeroPatrimonio,
    required this.dataAquisicao,
    this.statusOperacional = 'operando',
  });

  bool get isOperando => statusOperacional.toLowerCase() == 'operando';

  String get dataAquisicaoFormatada {
    final d = dataAquisicao.toLocal();
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    final ano = d.year.toString();
    return '$dia/$mes/$ano';
  }

  String get dataAquisicaoIso {
    final d = dataAquisicao.toLocal();
    final mes = d.month.toString().padLeft(2, '0');
    final dia = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mes-$dia';
  }

  factory MaquinaArcadeModel.fromMap(Map<String, dynamic> map) {
    final parsedDate = map['data_aquisicao'] != null
        ? DateTime.tryParse(map['data_aquisicao'].toString())
        : null;

    return MaquinaArcadeModel(
      id: map['id'] as int?,
      nomeJogo: (map['nome_jogo'] ?? '').toString().toLowerCase(),
      numeroPatrimonio:
          (map['numero_patrimonio'] ?? '').toString().toLowerCase(),
      dataAquisicao: parsedDate ?? DateTime.now(),
      statusOperacional:
          (map['status_operacional'] ?? 'operando').toString().toLowerCase(),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'nome_jogo': nomeJogo.trim().toLowerCase(),
      'numero_patrimonio': numeroPatrimonio.trim().toLowerCase(),
      'data_aquisicao': dataAquisicaoIso,
      'status_operacional': statusOperacional.trim().toLowerCase(),
    };
  }
}