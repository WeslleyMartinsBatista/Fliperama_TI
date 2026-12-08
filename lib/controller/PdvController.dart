import 'package:flutter/material.dart';

import '../model/ProdutoModel.dart';
import '../model/VendaPdvModel.dart';
import '../service/PdvService.dart';

class PdvController extends ChangeNotifier {
  final PdvService _service;
  final List<Map<String, dynamic>> _vendasRegistradas = [];

  PdvController({PdvService? service}) : _service = service ?? PdvService();

  CaixaSessaoModel? _caixaAberto;
  List<ProdutoModel> _catalogo = [];
  final List<ItemCarrinhoPdv> _carrinho = [];

  bool _isLoading = false;
  bool _isFinalizando = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _formaPagamento = 'dinheiro';
  double _desconto = 0.0;
  double _valorRecebido = 0.0;

  CaixaSessaoModel? get caixaAberto => _caixaAberto;
  List<ProdutoModel> get catalogo => List.unmodifiable(_catalogo);
  List<ItemCarrinhoPdv> get carrinho => List.unmodifiable(_carrinho);
  bool get isLoading => _isLoading;
  bool get isFinalizando => _isFinalizando;
  String? get errorMessage => _errorMessage;
  String get formaPagamento => _formaPagamento;
  double get desconto => _desconto;

  double get valorRecebido =>
      _formaPagamento == 'dinheiro' ? _valorRecebido : valorTotal;

  List<Map<String, dynamic>> get vendasRegistradas =>
      List.unmodifiable(_vendasRegistradas);

  List<ProdutoModel> get produtosFiltrados {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _catalogo;
    return _catalogo.where((p) {
      final texto = [
        p.codigoInterno,
        p.nome,
        p.categoriaNome ?? '',
      ].join(' ').toLowerCase();
      return texto.contains(q);
    }).toList();
  }

  double get subtotal =>
      _carrinho.fold(0.0, (acc, item) => acc + item.subtotal);

  double get valorTotal {
    final total = subtotal - _desconto;
    return total < 0 ? 0.0 : total;
  }

  double get troco {
    if (_formaPagamento != 'dinheiro') return 0.0;
    final diff = _valorRecebido - valorTotal;
    return diff > 0 ? diff : 0.0;
  }

  double get totalItensCarrinho =>
      _carrinho.fold(0.0, (acc, item) => acc + item.quantidade);

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFormaPagamento(String forma) {
    _formaPagamento = forma;
    if (forma != 'dinheiro') {
      _valorRecebido = valorTotal;
    }
    notifyListeners();
  }

  void setDesconto(double valor) {
    _desconto = valor < 0 ? 0.0 : valor;
    notifyListeners();
  }

  void setValorRecebido(double valor) {
    _valorRecebido = valor < 0 ? 0.0 : valor;
    notifyListeners();
  }

  Future<void> inicializar(int operadorId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.buscarCaixaAberto(operadorId),
        _service.listarProdutosVenda(),
      ]);
      _caixaAberto = results[0] as CaixaSessaoModel?;
      _catalogo = results[1] as List<ProdutoModel>;
    } catch (e) {
      _errorMessage = 'Erro ao inicializar PDV: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> abrirCaixa({
    required int operadorId,
    required double saldoInicial,
  }) async {
    _isFinalizando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _caixaAberto = await _service.abrirCaixa(
        operadorId: operadorId,
        saldoInicial: saldoInicial,
      );
      _vendasRegistradas.clear();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao abrir caixa: $e';
      return false;
    } finally {
      _isFinalizando = false;
      notifyListeners();
    }
  }

  void adicionarAoCarrinho(ProdutoModel produto) {
    if (produto.saldoAtual <= 0) {
      _errorMessage = 'Produto "${produto.nome}" sem saldo em estoque.';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    final index = _carrinho.indexWhere((i) => i.produto.id == produto.id);
    if (index >= 0) {
      final atual = _carrinho[index];
      final novaQtd = atual.quantidade + 1;
      if (novaQtd > produto.saldoAtual) {
        _errorMessage =
            'Saldo máximo disponível para "${produto.nome}": ${produto.saldoAtual.toStringAsFixed(0)} ${produto.unidadeMedida}.';
        notifyListeners();
        return;
      }
      _carrinho[index] = atual.copyWith(quantidade: novaQtd);
    } else {
      _carrinho.add(ItemCarrinhoPdv(produto: produto, quantidade: 1));
    }
    notifyListeners();
  }

  void alterarQuantidade(int produtoId, double delta) {
    final index = _carrinho.indexWhere((i) => i.produto.id == produtoId);
    if (index < 0) return;

    final item = _carrinho[index];
    final novaQtd = double.parse((item.quantidade + delta).toStringAsFixed(3));

    if (novaQtd <= 0) {
      _carrinho.removeAt(index);
      _errorMessage = null;
      notifyListeners();
      return;
    }

    if (novaQtd > item.produto.saldoAtual) {
      _errorMessage =
          'Saldo insuficiente para "${item.produto.nome}" (disponível: ${item.produto.saldoAtual.toStringAsFixed(0)}).';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _carrinho[index] = item.copyWith(quantidade: novaQtd);
    notifyListeners();
  }

  void removerDoCarrinho(int produtoId) {
    _carrinho.removeWhere((i) => i.produto.id == produtoId);
    _errorMessage = null;
    notifyListeners();
  }

  void limparCarrinho() {
    _carrinho.clear();
    _desconto = 0.0;
    _valorRecebido = 0.0;
    _formaPagamento = 'dinheiro';
    _errorMessage = null;
    notifyListeners();
  }

  Future<int?> finalizarVenda(int operadorId) async {
    if (_caixaAberto == null) {
      _errorMessage = 'Abra o caixa antes de registrar uma venda.';
      notifyListeners();
      return null;
    }
    if (_carrinho.isEmpty) {
      _errorMessage = 'Adicione ao menos um item ao carrinho.';
      notifyListeners();
      return null;
    }
    if (_desconto > subtotal) {
      _errorMessage = 'O desconto não pode ser maior que o subtotal.';
      notifyListeners();
      return null;
    }
    if (_formaPagamento == 'dinheiro' && _valorRecebido < valorTotal) {
      _errorMessage = 'Valor recebido inferior ao total da venda.';
      notifyListeners();
      return null;
    }

    _isFinalizando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final totalVenda = valorTotal;
      final formaPgto = _formaPagamento;

      final vendaId = await _service.registrarVenda(
        caixaId: _caixaAberto!.id,
        operadorId: operadorId,
        itens: List.from(_carrinho),
        subtotal: subtotal,
        desconto: _desconto,
        valorTotal: totalVenda,
        valorRecebido: valorRecebido,
        troco: troco,
        formaPagamento: formaPgto,
      );

      // Registra o resumo da venda no histórico da sessão atual
      _vendasRegistradas.insert(0, {
        'id': vendaId,
        'valorTotal': totalVenda,
        'formaPagamento': formaPgto,
        'dataHora': DateTime.now(),
      });

      limparCarrinho();
      await _atualizarCatalogoSilenciosamente();
      return vendaId;
    } catch (e) {
      _errorMessage = 'Erro ao registrar venda: $e';
      return null;
    } finally {
      _isFinalizando = false;
      notifyListeners();
    }
  }

  Future<void> _atualizarCatalogoSilenciosamente() async {
    try {
      _catalogo = await _service.listarProdutosVenda();
    } catch (_) {
      // Ignora falha de rede secundária para não invalidar a venda já concluída
    }
  }

  Future<bool> fecharCaixa(int operadorId) async {
    if (_caixaAberto == null) return false;

    _isFinalizando = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.fecharCaixa(_caixaAberto!.id);
      _caixaAberto = null;
      _vendasRegistradas.clear();
      limparCarrinho();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao fechar caixa: $e';
      return false;
    } finally {
      _isFinalizando = false;
      notifyListeners();
    }
  }
}
