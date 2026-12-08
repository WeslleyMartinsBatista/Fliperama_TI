import 'package:flutter/material.dart';

import '../model/ColaboradorModel.dart';
import '../model/ProdutoModel.dart';
import '../service/SaidaInternaService.dart';

class SaidaInternaController extends ChangeNotifier {
  final SaidaInternaService _service;

  SaidaInternaController({SaidaInternaService? service})
      : _service = service ?? SaidaInternaService();

  List<ProdutoModel> _produtos = [];
  List<Map<String, dynamic>> _historico = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<ProdutoModel> get produtos => List.unmodifiable(_produtos);
  List<Map<String, dynamic>> get historico => List.unmodifiable(_historico);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  List<ProdutoModel> get produtosFiltrados {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _produtos;
    return _produtos.where((p) {
      final texto = [
        p.codigoInterno,
        p.nome,
        p.categoriaNome ?? '',
      ].join(' ').toLowerCase();
      return texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> carregarDados() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.listarProdutosAtivos(),
        _service.listarSaidasInternasRecentes(),
      ]);
      _produtos = results[0] as List<ProdutoModel>;
      _historico = results[1] as List<Map<String, dynamic>>;
    } catch (e) {
      _errorMessage = 'Erro ao carregar dados de manutenção/saídas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registrarSaida({
    required ColaboradorModel? colaborador,
    required int? produtoId,
    required String motivo,
    required double quantidade,
    String? documentoReferencia,
  }) async {
    if (colaborador == null) {
      _errorMessage = 'Colaborador não identificado na sessão.';
      notifyListeners();
      return false;
    }
    if (produtoId == null || produtoId <= 0) {
      _errorMessage = 'Selecione uma peça, insumo ou produto.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.registrarSaidaInterna(
        colaborador: colaborador,
        produtoId: produtoId,
        motivo: motivo,
        quantidade: quantidade,
        documentoReferencia: documentoReferencia,
      );
      await carregarDados();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}