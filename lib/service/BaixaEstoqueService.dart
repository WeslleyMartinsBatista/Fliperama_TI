import 'package:supabase_flutter/supabase_flutter.dart';

class BaixaEstoqueService {
  final SupabaseClient _client;

  BaixaEstoqueService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Valida se há saldo suficiente para todos os itens antes de concluir a venda.
  Future<void> validarDisponibilidadeItens(
    List<Map<String, dynamic>> itens,
  ) async {
    for (final item in itens) {
      final produtoId = (item['produto_id'] as num).toInt();
      final quantidadeSolicitada = (item['quantidade'] as num).toDouble();

      final row = await _client
          .from('produtos')
          .select('id, nome, saldo_atual, unidade_medida')
          .eq('id', produtoId)
          .single();

      final saldoAtual = (row['saldo_atual'] as num?)?.toDouble() ?? 0.0;
      final nome = (row['nome'] ?? 'produto').toString();
      final unidade = (row['unidade_medida'] ?? 'un').toString();

      if (saldoAtual < quantidadeSolicitada) {
        throw Exception(
          'Estoque insuficiente para "$nome": disponível ${saldoAtual.toStringAsFixed(0)} $unidade, solicitado ${quantidadeSolicitada.toStringAsFixed(0)} $unidade.',
        );
      }
    }
  }
}