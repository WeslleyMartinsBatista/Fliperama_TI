import 'package:flutter/material.dart';

import '../model/MaquinaArcadeModel.dart';
import '../service/MaquinaArcadeService.dart';

class MaquinaArcadeController extends ChangeNotifier {
  final MaquinaArcadeService _service;

  MaquinaArcadeController({MaquinaArcadeService? service})
      : _service = service ?? MaquinaArcadeService();

  List<MaquinaArcadeModel> _maquinas = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filtroStatus = 'todos'; // 'todos', 'operando', 'manutencao', 'inativa'

  List<MaquinaArcadeModel> get maquinas => _maquinas;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get filtroStatus => _filtroStatus;

  List<MaquinaArcadeModel> get maquinasFiltradas {
    return _maquinas.where((m) {
      final matchesStatus =
          _filtroStatus == 'todos' || m.statusOperacional == _filtroStatus;

      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesStatus;

      final texto = [
        m.nomeJogo,
        m.numeroPatrimonio,
        m.statusOperacional,
        m.dataAquisicaoFormatada,
      ].join(' ').toLowerCase();

      return matchesStatus && texto.contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setFiltroStatus(String status) {
    _filtroStatus = status;
    notifyListeners();
  }

  Future<void> carregarMaquinas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _maquinas = await _service.listarMaquinas();
    } catch (e) {
      _errorMessage = 'Erro ao carregar máquinas de arcade: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> salvarMaquina(MaquinaArcadeModel maquina) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (maquina.id == null) {
        final criada = await _service.criarMaquina(maquina);
        _maquinas = [..._maquinas, criada];
      } else {
        final atualizada = await _service.atualizarMaquina(maquina);
        _maquinas = _maquinas
            .map((item) => item.id == atualizada.id ? atualizada : item)
            .toList();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar máquina de arcade: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> alternarOperacao(MaquinaArcadeModel maquina) async {
    if (maquina.id == null) return false;
    final novoStatus = maquina.isOperando ? 'manutencao' : 'operando';

    _errorMessage = null;
    try {
      final atualizada = await _service.alterarStatus(maquina.id!, novoStatus);
      _maquinas = _maquinas
          .map((item) => item.id == atualizada.id ? atualizada : item)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao alterar status da máquina: $e';
      notifyListeners();
      return false;
    }
  }
}