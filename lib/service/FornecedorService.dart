import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/FornecedorModel.dart';

class FornecedorService {
  final SupabaseClient _client;

  FornecedorService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _table = 'fornecedores';

  Future<List<FornecedorModel>> listarFornecedores() async {
    final rows = await _client
        .from(_table)
        .select(
          'id, razao_social, documento_fiscal, contato, telefone, email, categoria_fornecimento, situacao',
        )
        .order('id', ascending: true);

    return (rows as List)
        .map((row) => FornecedorModel.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<FornecedorModel> criarFornecedor(FornecedorModel fornecedor) async {
    final created = await _client
        .from(_table)
        .insert(fornecedor.toInsertMap())
        .select()
        .single();

    return FornecedorModel.fromMap(Map<String, dynamic>.from(created));
  }

  Future<FornecedorModel> atualizarFornecedor(FornecedorModel fornecedor) async {
    if (fornecedor.id == null) {
      throw ArgumentError('ID do fornecedor é obrigatório para atualização.');
    }

    final updated = await _client
        .from(_table)
        .update(fornecedor.toInsertMap())
        .eq('id', fornecedor.id!)
        .select()
        .single();

    return FornecedorModel.fromMap(Map<String, dynamic>.from(updated));
  }

  Future<FornecedorModel> alterarSituacao(int id, String novaSituacao) async {
    final normalized = novaSituacao.trim().toLowerCase();
    final updated = await _client
        .from(_table)
        .update({'situacao': normalized})
        .eq('id', id)
        .select()
        .single();

    return FornecedorModel.fromMap(Map<String, dynamic>.from(updated));
  }
}