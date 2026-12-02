import 'package:flutter/material.dart';

import '../model/FornecedorModel.dart';
import '../service/FornecedorService.dart';

class FornecedorController extends ChangeNotifier {
  final FornecedorService _service;

  FornecedorController({FornecedorService? service})
      : _service = service ?? FornecedorService();

  List<FornecedorModel> _fornecedores = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filtroSituacao = 'todos'; // 'todos', 'ativo', 'inativo'

  List<FornecedorModel> get fornecedores => _fornecedores;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filtroSituacao => _filtroSituacao;

  List<FornecedorModel> get fornecedoresFiltrados {
    return _fornecedores.where((f) {
      final matchesStatus =
          _filtroSituacao == 'todos' ||
          f.situacao.toLowerCase() == _filtroSituacao;

      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesStatus;

      final texto = [
        f.razaoSocial,
        f.documentoFiscal,
        f.contato ?? '',
        f.telefone ?? '',
        f.email ?? '',
        f.categoriaFornecimento ?? '',
      ].join(' ').toLowerCase();

      return matchesStatus && texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFiltroSituacao(String value) {
    _filtroSituacao = value;
    notifyListeners();
  }

  Future<void> carregarFornecedores() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _fornecedores = await _service.listarFornecedores();
    } catch (e) {
      _errorMessage = 'Erro ao carregar fornecedores: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> salvarFornecedor(FornecedorModel fornecedor) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (fornecedor.id == null) {
        final criado = await _service.criarFornecedor(fornecedor);
        _fornecedores = [..._fornecedores, criado];
      } else {
        final atualizado = await _service.atualizarFornecedor(fornecedor);
        _fornecedores = _fornecedores
            .map((item) => item.id == atualizado.id ? atualizado : item)
            .toList();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar fornecedor: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> alternarSituacao(FornecedorModel fornecedor) async {
    if (fornecedor.id == null) return false;
    final novaSituacao = fornecedor.isAtivo ? 'inativo' : 'ativo';

    _errorMessage = null;
    try {
      final atualizado =
          await _service.alterarSituacao(fornecedor.id!, novaSituacao);
      _fornecedores = _fornecedores
          .map((item) => item.id == atualizado.id ? atualizado : item)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao alterar situação: $e';
      notifyListeners();
      return false;
    }
  }
}