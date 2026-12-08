import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/MaquinaArcadeModel.dart';

class MaquinaArcadeService {
  final SupabaseClient _client;

  MaquinaArcadeService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _table = 'maquinas_arcade';

  Future<List<MaquinaArcadeModel>> listarMaquinas() async {
    final rows = await _client
        .from(_table)
        .select('id, nome_jogo, numero_patrimonio, data_aquisicao, status_operacional')
        .order('id', ascending: true);

    return (rows as List)
        .map((e) => MaquinaArcadeModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<MaquinaArcadeModel> criarMaquina(MaquinaArcadeModel maquina) async {
    final created = await _client
        .from(_table)
        .insert(maquina.toInsertMap())
        .select('id, nome_jogo, numero_patrimonio, data_aquisicao, status_operacional')
        .single();

    return MaquinaArcadeModel.fromMap(Map<String, dynamic>.from(created));
  }

  Future<MaquinaArcadeModel> atualizarMaquina(MaquinaArcadeModel maquina) async {
    if (maquina.id == null) {
      throw ArgumentError('ID da máquina é obrigatório para atualização.');
    }

    final updated = await _client
        .from(_table)
        .update(maquina.toInsertMap())
        .eq('id', maquina.id!)
        .select('id, nome_jogo, numero_patrimonio, data_aquisicao, status_operacional')
        .single();

    return MaquinaArcadeModel.fromMap(Map<String, dynamic>.from(updated));
  }

  Future<MaquinaArcadeModel> alterarStatus(int id, String novoStatus) async {
    final updated = await _client
        .from(_table)
        .update({'status_operacional': novoStatus.trim().toLowerCase()})
        .eq('id', id)
        .select('id, nome_jogo, numero_patrimonio, data_aquisicao, status_operacional')
        .single();

    return MaquinaArcadeModel.fromMap(Map<String, dynamic>.from(updated));
  }
}