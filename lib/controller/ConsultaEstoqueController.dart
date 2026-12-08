import 'package:flutter/material.dart';

import '../model/ProdutoModel.dart';
import '../service/ProdutoService.dart';

enum NivelAlertaEstoque {
  todos,
  emAlerta, // saldoAtual <= estoqueMinimo (inclui zerado)
  criticoZerado, // saldoAtual <= 0
  normal, // saldoAtual > estoqueMinimo
}

class ConsultaEstoqueController extends ChangeNotifier {
  final ProdutoService _produtoService;

  ConsultaEstoqueController({ProdutoService? produtoService})
      : _produtoService = produtoService ?? ProdutoService();

  List<ProdutoModel> _produtos = [];
  List<CategoriaProdutoModel> _categorias = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  int? _filtroCategoriaId;
  String _filtroSituacao = 'ativo'; // 'todos', 'ativo', 'inativo'
  NivelAlertaEstoque _filtroAlerta = NivelAlertaEstoque.todos;

  List<ProdutoModel> get produtos => _produtos;
  List<CategoriaProdutoModel> get categorias => _categorias;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get filtroCategoriaId => _filtroCategoriaId;
  String get filtroSituacao => _filtroSituacao;
  NivelAlertaEstoque get filtroAlerta => _filtroAlerta;

  bool _isCriticoZerado(ProdutoModel p) => p.saldoAtual <= 0;
  bool _isEmAlerta(ProdutoModel p) =>
      p.isAtivo && p.saldoAtual <= p.estoqueMinimo;

  int get totalItens => _produtosFiltradosBase.length;

  int get totalEmAlerta =>
      _produtosFiltradosBase.where((p) => _isEmAlerta(p)).length;

  int get totalZerados =>
      _produtosFiltradosBase.where((p) => p.isAtivo && _isCriticoZerado(p)).length;

  double get valorTotalCusto => _produtosFiltradosBase.fold(
        0.0,
        (acc, p) => acc + (p.saldoAtual * p.precoCusto),
      );

  double get valorTotalVenda => _produtosFiltradosBase.fold(
        0.0,
        (acc, p) => acc + (p.saldoAtual * p.precoVenda),
      );

  List<ProdutoModel> get _produtosFiltradosBase {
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
        p.situacao,
      ].join(' ').toLowerCase();

      return matchesCat && matchesSit && texto.contains(q);
    }).toList();
  }

  List<ProdutoModel> get produtosExibidos {
    return _produtosFiltradosBase.where((p) {
      switch (_filtroAlerta) {
        case NivelAlertaEstoque.emAlerta:
          return _isEmAlerta(p);
        case NivelAlertaEstoque.criticoZerado:
          return p.isAtivo && _isCriticoZerado(p);
        case NivelAlertaEstoque.normal:
          return p.isAtivo && !_isEmAlerta(p);
        case NivelAlertaEstoque.todos:
          return true;
      }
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

  void setFiltroAlerta(NivelAlertaEstoque nivel) {
    _filtroAlerta = nivel;
    notifyListeners();
  }

  void limparFiltros() {
    _searchQuery = '';
    _filtroCategoriaId = null;
    _filtroSituacao = 'ativo';
    _filtroAlerta = NivelAlertaEstoque.todos;
    notifyListeners();
  }

  Future<void> carregarEstoque() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _produtoService.listarProdutos(),
        _produtoService.listarCategorias(),
      ]);
      _produtos = results[0] as List<ProdutoModel>;
      _categorias = results[1] as List<CategoriaProdutoModel>;
    } catch (e) {
      _errorMessage = 'Erro ao consultar estoque: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}