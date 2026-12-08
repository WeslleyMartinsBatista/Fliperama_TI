import 'package:flutter/material.dart';

import '../model/FornecedorModel.dart';
import '../model/MovimentacaoEstoqueModel.dart';
import '../model/ProdutoModel.dart';
import '../service/EntradaMercadoriaService.dart';

class EntradaMercadoriaController extends ChangeNotifier {
  final EntradaMercadoriaService _service;

  EntradaMercadoriaController({EntradaMercadoriaService? service})
      : _service = service ?? EntradaMercadoriaService();

  List<MovimentacaoEstoqueModel> _entradas = [];
  List<ProdutoModel> _produtos = [];
  List<FornecedorModel> _fornecedores = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<MovimentacaoEstoqueModel> get entradas => _entradas;
  List<ProdutoModel> get produtos => _produtos;
  List<FornecedorModel> get fornecedores => _fornecedores;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  List<MovimentacaoEstoqueModel> get entradasFiltradas {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _entradas;
    return _entradas.where((m) {
      final texto = [
        m.produtoNome ?? '',
        m.codigoInterno ?? '',
        m.fornecedorNome ?? '',
        m.motivo,
        m.documentoReferencia ?? '',
        m.colaboradorNome ?? '',
      ].join(' ').toLowerCase();
      return texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  Future<void> carregarDados() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.listarEntradas(),
        _service.listarProdutosAtivos(),
        _service.listarFornecedoresAtivos(),
      ]);
      _entradas = results[0] as List<MovimentacaoEstoqueModel>;
      _produtos = results[1] as List<ProdutoModel>;
      _fornecedores = results[2] as List<FornecedorModel>;
    } catch (e) {
      _errorMessage = 'Erro ao carregar entradas de mercadorias: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> salvarEntrada({
    required MovimentacaoEstoqueModel entrada,
    required ProdutoModel produtoSelecionado,
    bool atualizarPrecoCusto = true,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final criada = await _service.registrarEntrada(
        entrada: entrada,
        produtoAtual: produtoSelecionado,
        atualizarPrecoCusto: atualizarPrecoCusto,
      );
      _entradas = [criada, ..._entradas];

      final novoSaldo = produtoSelecionado.saldoAtual + entrada.quantidade;
      _produtos = _produtos.map((p) {
        if (p.id != produtoSelecionado.id) return p;
        return ProdutoModel(
          id: p.id,
          categoriaId: p.categoriaId,
          categoriaNome: p.categoriaNome,
          codigoInterno: p.codigoInterno,
          nome: p.nome,
          unidadeMedida: p.unidadeMedida,
          precoCusto: (atualizarPrecoCusto && entrada.custoUnitario > 0)
              ? entrada.custoUnitario
              : p.precoCusto,
          precoVenda: p.precoVenda,
          saldoAtual: novoSaldo,
          estoqueMinimo: p.estoqueMinimo,
          situacao: p.situacao,
        );
      }).toList();

      return true;
    } catch (e) {
      _errorMessage = 'Erro ao registrar entrada: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}