import 'package:flutter/material.dart';

import '../model/ColaboradorModel.dart';
import '../service/HistoricoMovimentacaoService.dart';

class HistoricoMovimentacaoController extends ChangeNotifier {
  final HistoricoMovimentacaoService _service;

  HistoricoMovimentacaoController({HistoricoMovimentacaoService? service})
      : _service = service ?? HistoricoMovimentacaoService();

  List<HistoricoMovimentacaoItem> _itens = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filtroOrigem = 'todos'; // 'todos', 'estoque', 'caixa'

  List<HistoricoMovimentacaoItem> get itens => List.unmodifiable(_itens);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filtroOrigem => _filtroOrigem;

  List<HistoricoMovimentacaoItem> get itensFiltrados {
    final q = _searchQuery.trim().toLowerCase();
    return _itens.where((item) {
      if (_filtroOrigem != 'todos' && item.origem != _filtroOrigem) {
        return false;
      }
      if (q.isEmpty) return true;
      final texto = [
        item.id,
        item.tipo,
        item.titulo,
        item.subtitulo,
        item.detalheValor,
        item.responsavel ?? '',
      ].join(' ').toLowerCase();
      return texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFiltroOrigem(String origem) {
    _filtroOrigem = origem;
    notifyListeners();
  }

  Future<void> carregarHistorico({
    required ColaboradorModel? colaborador,
    int? caixaIdAtivo,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _service.buscarHistoricoPorPerfil(
        colaborador: colaborador,
        caixaIdAtivo: caixaIdAtivo,
      );
    } catch (e) {
      _errorMessage = 'Erro ao carregar histórico de movimentações: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}