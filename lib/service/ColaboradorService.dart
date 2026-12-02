import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ColaboradorModel.dart';

class ColaboradorService {
  final SupabaseClient _client;

  ColaboradorService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _table = 'colaboradores';
  static const String _selectWithPerfil = '''
    id,
    perfil_id,
    nome_completo,
    cpf,
    login,
    cargo,
    telefone,
    email,
    data_admissao,
    salario_base,
    status,
    perfis_acesso ( id, nome, ativo )
  ''';

  Future<List<Map<String, dynamic>>> listarPerfisAcesso() async {
    final rows = await _client
        .from('perfis_acesso')
        .select('id, nome')
        .eq('ativo', true)
        .order('id', ascending: true);

    return (rows as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<ColaboradorModel>> listarColaboradores() async {
    final rows = await _client
        .from(_table)
        .select(_selectWithPerfil)
        .order('id', ascending: true);

    return (rows as List)
        .map((row) => ColaboradorModel.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<ColaboradorModel> criarColaborador(ColaboradorModel colaborador) async {
    final created = await _client
        .from(_table)
        .insert(colaborador.toInsertMap(includePassword: true))
        .select(_selectWithPerfil)
        .single();

    return ColaboradorModel.fromMap(Map<String, dynamic>.from(created));
  }

  Future<ColaboradorModel> atualizarColaborador(
    ColaboradorModel colaborador,
  ) async {
    if (colaborador.id == null) {
      throw ArgumentError('ID do colaborador é obrigatório para atualização.');
    }

    final includePass =
        colaborador.senhaHash != null && colaborador.senhaHash!.trim().isNotEmpty;

    final updated = await _client
        .from(_table)
        .update(colaborador.toInsertMap(includePassword: includePass))
        .eq('id', colaborador.id!)
        .select(_selectWithPerfil)
        .single();

    return ColaboradorModel.fromMap(Map<String, dynamic>.from(updated));
  }

  Future<ColaboradorModel> alterarStatus(int id, String novoStatus) async {
    final updated = await _client
        .from(_table)
        .update({'status': novoStatus.trim().toLowerCase()})
        .eq('id', id)
        .select(_selectWithPerfil)
        .single();

    return ColaboradorModel.fromMap(Map<String, dynamic>.from(updated));
  }
}