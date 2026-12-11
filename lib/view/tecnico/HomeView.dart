import 'package:flutter/material.dart';

import '../../model/ColaboradorModel.dart';
import '../../service/LoginService.dart';
import '../LoginView.dart';
import '../SaidaInternaView.dart';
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
  int _abaAtual = 0; // 0 = Manutenção, 1 = Histórico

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
        'tecnico@arcade.com';

    return Scaffold(
      backgroundColor: const Color(0xFF0B0718),
      appBar: AppBar(
        backgroundColor: const Color(0xFF140D26),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.build_rounded, color: Color(0xFF00E5FF)),
            const SizedBox(width: 10),
            const Text(
              'ARCADE MANUTENÇÃO',
              style: TextStyle(
                color: Color(0xFF00E5FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE600).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFE600)),
              ),
              child: const Text(
                'PERFIL TÉCNICO',
                style: TextStyle(
                  color: Color(0xFFFFE600),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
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
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF2A85)),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _abaAtual = _abaAtual == 0 ? 1 : 0;
              });
            },
            icon: Icon(
              _abaAtual == 0 ? Icons.history_rounded : Icons.build_rounded,
              color: const Color(0xFF00E5FF),
              size: 18,
            ),
            label: Text(
              _abaAtual == 0 ? 'Meu Histórico' : 'Saída Interna',
              style: const TextStyle(color: Color(0xFF00E5FF)),
            ),
          ),
        ],
      ),
      body: _abaAtual == 0
          ? SaidaInternaView(colaborador: widget.colaborador)
          : HistoricoMovimentacaoView(colaborador: widget.colaborador),
    );
  }
}