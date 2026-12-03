import 'package:flutter/material.dart';

import '../model/ProdutoModel.dart';
import '../service/ProdutoService.dart';

class ProdutoController extends ChangeNotifier {
  final ProdutoService _service;

  ProdutoController({ProdutoService? service})
      : _service = service ?? ProdutoService();

  List<ProdutoModel> _produtos = [];
  List<CategoriaProdutoModel> _categorias = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';
  int? _filtroCategoriaId; // null = todas
  String _filtroSituacao = 'todos'; // 'todos', 'ativo', 'inativo'

  List<ProdutoModel> get produtos => _produtos;
  List<CategoriaProdutoModel> get categorias => _categorias;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  int? get filtroCategoriaId => _filtroCategoriaId;
  String get filtroSituacao => _filtroSituacao;

  List<ProdutoModel> get produtosFiltrados {
    return _produtos.where((p) {
      final matchesCat =
          _filtroCategoriaId == null || p.categoriaId == _filtroCategoriaId;
      final matchesSit =
          _filtroSituacao == 'todos' || p.situacao == _filtroSituacao;

      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesCat && matchesSit;

      final texto = [
        p.codigoInterno,
        p.nome,
        p.unidadeMedida,
        p.categoriaNome ?? '',
      ].join(' ').toLowerCase();

      return matchesCat && matchesSit && texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFiltroCategoria(int? categoriaId) {
    _filtroCategoriaId = categoriaId;
    notifyListeners();
  }

  void setFiltroSituacao(String situacao) {
    _filtroSituacao = situacao;
    notifyListeners();
  }

  Future<void> carregarDados() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.listarProdutos(),
        _service.listarCategorias(),
      ]);
      _produtos = results[0] as List<ProdutoModel>;
      _categorias = results[1] as List<CategoriaProdutoModel>;
    } catch (e) {
      _errorMessage = 'Erro ao carregar produtos e insumos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> salvarProduto(ProdutoModel produto) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (produto.id == null) {
        final criado = await _service.criarProduto(produto);
        _produtos = [..._produtos, criado];
      } else {
        final atualizado = await _service.atualizarProduto(produto);
        _produtos = _produtos
            .map((item) => item.id == atualizado.id ? atualizado : item)
            .toList();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar produto/insumo: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> alternarSituacao(ProdutoModel produto) async {
    if (produto.id == null) return false;
    final novaSituacao = produto.isAtivo ? 'inativo' : 'ativo';

    _errorMessage = null;
    try {
      final atualizado =
          await _service.alterarSituacao(produto.id!, novaSituacao);
      _produtos = _produtos
          .map((item) => item.id == atualizado.id ? atualizado : item)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao alterar situação do produto: $e';
      notifyListeners();
      return false;
    }
  }
}