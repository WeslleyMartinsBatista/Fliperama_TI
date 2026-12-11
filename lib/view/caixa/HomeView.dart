import 'package:flutter/material.dart';

import '../../controller/PdvController.dart';
import '../../model/ColaboradorModel.dart';
import '../../service/LoginService.dart';
import '../EstornoVendaView.dart';
import '../LoginView.dart';
import 'PdvView.dart';
import '../HistoricoMovimentacaoView.dart';

class HomeView extends StatefulWidget {
  final ColaboradorModel? colaborador;

  const HomeView({
    super.key,
    this.colaborador,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _loginService = LoginService();
  final _pdvController = PdvController();
  int _abaAtual = 0;

  int get _operadorId {
    final id = widget.colaborador?.id;
    return (id != null && id > 0) ? id : 0;
  }

  @override
  void initState() {
    super.initState();
    if (_operadorId > 0) {
      _pdvController.inicializar(_operadorId);
    }
  }

  @override
  void dispose() {
    _pdvController.dispose();
    super.dispose();
  }

  Future<void> _alternarEstadoCaixa() async {
    if (_operadorId == 0 || _pdvController.isFinalizando) return;

    if (_pdvController.caixaAberto != null) {
      await _pdvController.fecharCaixa(_operadorId);
    } else {
      await _pdvController.abrirCaixa(
        operadorId: _operadorId,
        saldoInicial: 0.00,
      );
    }
  }

  Future<void> _handleLogout() async {
    await _loginService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final operatorLabel = widget.colaborador?.nomeCompleto ??
        _loginService.currentUser?.email ??
        'caixa@arcade.com';

    return AnimatedBuilder(
      animation: _pdvController,
      builder: (context, _) {
        final caixaAberto = _pdvController.caixaAberto != null;

        return Scaffold(
          backgroundColor: const Color(0xFF0B0718),
          appBar: AppBar(
            backgroundColor: const Color(0xFF140D26),
            elevation: 0,
            title: Row(
              children: [
                const Icon(
                  Icons.point_of_sale_rounded,
                  color: Color(0xFF00E5FF),
                ),
                const SizedBox(width: 10),
                const Text(
                  'ARCADE PDV',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: caixaAberto
                        ? const Color(0xFF00E5FF).withValues(alpha: 0.15)
                        : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: caixaAberto ? const Color(0xFF00E5FF) : Colors.red,
                    ),
                  ),
                  child: Text(
                    caixaAberto ? 'CAIXA ABERTO' : 'CAIXA FECHADO',
                    style: TextStyle(
                      color: caixaAberto
                          ? const Color(0xFF00E5FF)
                          : Colors.redAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Atualizar produtos',
                onPressed: _pdvController.isLoading
                    ? null
                    : () => _pdvController.inicializar(_operadorId),
                icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
              ),
              TextButton.icon(
                onPressed:
                    _pdvController.isFinalizando ? null : _alternarEstadoCaixa,
                icon: Icon(
                  caixaAberto ? Icons.lock_outline : Icons.lock_open,
                  color: const Color(0xFFFFE600),
                  size: 18,
                ),
                label: Text(
                  caixaAberto ? 'Fechar Caixa' : 'Abrir Caixa',
                  style: const TextStyle(color: Color(0xFFFFE600)),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _abaAtual = _abaAtual == 0 ? 1 : 0;
                  });
                },
                icon: Icon(
                  _abaAtual == 0 ? Icons.undo_rounded : Icons.point_of_sale_rounded,
                  color: const Color(0xFFFF2A85),
                  size: 18,
                ),
                label: Text(
                  _abaAtual == 0 ? 'Estornos' : 'Voltar ao PDV',
                  style: const TextStyle(color: Color(0xFFFF2A85)),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _abaAtual = _abaAtual == 2 ? 0 : 2;
                  });
                },
                icon: Icon(
                  _abaAtual == 2 ? Icons.point_of_sale_rounded : Icons.history_rounded,
                  color: const Color(0xFF00E5FF),
                  size: 18,
                ),
                label: Text(
                  _abaAtual == 2 ? 'Voltar ao PDV' : 'Histórico',
                  style: const TextStyle(color: Color(0xFF00E5FF)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    operatorLabel,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Sair',
                onPressed: _handleLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFFF2A85),
                ),
              ),
            ],
          ),
          body: _abaAtual == 0
              ? PdvView(
                  operadorId: _operadorId,
                  controller: _pdvController,
                )
              : _abaAtual == 1
                  ? EstornoVendaView(
                      colaborador: widget.colaborador,
                      caixaId: _pdvController.caixaAberto?.id,
                    )
                  : HistoricoMovimentacaoView(
                      colaborador: widget.colaborador,
                      caixaIdAtivo: _pdvController.caixaAberto?.id,
                    ),
        );
      },
    );
  }
}