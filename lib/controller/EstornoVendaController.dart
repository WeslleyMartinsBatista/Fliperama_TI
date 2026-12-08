import 'package:flutter/material.dart';

import '../model/ColaboradorModel.dart';
import '../service/EstornoVendaService.dart';

class EstornoVendaController extends ChangeNotifier {
  final EstornoVendaService _service;

  EstornoVendaController({EstornoVendaService? service})
      : _service = service ?? EstornoVendaService();

  List<Map<String, dynamic>> _vendas = [];
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _apenasConcluidas = true;

  List<Map<String, dynamic>> get vendas => List.unmodifiable(_vendas);

  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  bool get apenasConcluidas => _apenasConcluidas;

  List<Map<String, dynamic>> get vendasFiltradas {
    final q = _searchQuery.trim().toLowerCase();
    return _vendas.where((v) {
      final status = (v['status'] ?? '').toString().toLowerCase();
      if (_apenasConcluidas && status != 'concluida') {
        return false;
      }
      if (q.isEmpty) return true;
      final idStr = '#${v['id']}';
      final colab = (v['colaboradores'] as Map<String, dynamic>?)?['nome_completo']
              ?.toString() ??
          '';
      return idStr.contains(q) ||
          v['id'].toString().contains(q) ||
          status.contains(q) ||
          colab.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setApenasConcluidas(bool value) {
    _apenasConcluidas = value;
    notifyListeners();
  }

  Future<void> carregarVendas({int? caixaId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _vendas = await _service.listarVendasParaEstorno(caixaId: caixaId);
    } catch (e) {
      _errorMessage = 'Erro ao carregar vendas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> estornarVenda({
    required ColaboradorModel? colaborador,
    required int vendaId,
    required String justificativa,
    int? caixaId,
  }) async {
    if (colaborador == null) {
      _errorMessage = 'Colaborador não identificado na sessão.';
      notifyListeners();
      return false;
    }

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.cancelarEstornarVenda(
        colaborador: colaborador,
        vendaId: vendaId,
        justificativa: justificativa,
      );
      await carregarVendas(caixaId: caixaId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}