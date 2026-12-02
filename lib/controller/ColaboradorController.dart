import 'package:flutter/material.dart';

import '../model/ColaboradorModel.dart';
import '../service/ColaboradorService.dart';

class ColaboradorController extends ChangeNotifier {
  final ColaboradorService _service;

  ColaboradorController({ColaboradorService? service})
      : _service = service ?? ColaboradorService();

  List<ColaboradorModel> _colaboradores = [];
  List<Map<String, dynamic>> _perfis = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filtroStatus = 'todos'; // 'todos', 'ativo', 'ferias', 'desativado'

  List<ColaboradorModel> get colaboradores => _colaboradores;
  List<Map<String, dynamic>> get perfis => _perfis;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get filtroStatus => _filtroStatus;

  List<ColaboradorModel> get colaboradoresFiltrados {
    return _colaboradores.where((c) {
      final matchesStatus =
          _filtroStatus == 'todos' || c.status.toLowerCase() == _filtroStatus;

      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesStatus;

      final texto = [
        c.nomeCompleto,
        c.cpf,
        c.login,
        c.cargo,
        c.email,
        c.telefone ?? '',
        c.perfilNome ?? '',
      ].join(' ').toLowerCase();

      return matchesStatus && texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFiltroStatus(String value) {
    _filtroStatus = value;
    notifyListeners();
  }

    Future<void> carregarDados() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final colaboradoresFuture = _service.listarColaboradores();
      final perfisFuture = _service.listarPerfisAcesso();

      await Future.wait([colaboradoresFuture, perfisFuture]);

      _colaboradores = await colaboradoresFuture;
      _perfis = await perfisFuture;
    } catch (e) {
      _errorMessage = 'Erro ao carregar funcionários: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> salvarColaborador(ColaboradorModel colaborador) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (colaborador.id == null) {
        final criado = await _service.criarColaborador(colaborador);
        _colaboradores = [..._colaboradores, criado];
      } else {
        final atualizado = await _service.atualizarColaborador(colaborador);
        _colaboradores = _colaboradores
            .map((item) => item.id == atualizado.id ? atualizado : item)
            .toList();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar funcionário: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> alternarStatus(ColaboradorModel colaborador) async {
    if (colaborador.id == null) return false;
    // RN-06: Exclusão lógica alternando entre 'ativo' e 'desativado'
    final novoStatus = colaborador.isAtivo ? 'desativado' : 'ativo';

    _errorMessage = null;
    try {
      final atualizado =
          await _service.alterarStatus(colaborador.id!, novoStatus);
      _colaboradores = _colaboradores
          .map((item) => item.id == atualizado.id ? atualizado : item)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao alterar status do funcionário: $e';
      notifyListeners();
      return false;
    }
  }
}