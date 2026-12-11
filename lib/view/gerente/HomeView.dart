import 'package:flutter/material.dart';

import '../../model/ColaboradorModel.dart';
import '../../service/LoginService.dart';
import '../LoginView.dart';
import 'ConsultaEstoqueView.dart';
import 'EntradaMercadoriasView.dart';
import 'MaquinasArcadeView.dart';
import 'ProdutosView.dart';
import '../HistoricoMovimentacaoView.dart';

class HomeView extends StatefulWidget {
  final ColaboradorModel colaborador;

  const HomeView({
    super.key,
    required this.colaborador,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final LoginService _loginService = LoginService();
  int _selectedIndex = 0;

  Future<void> _logout() async {
    await _loginService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (_) => false,
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return ProdutosView(perfilUsuario: widget.colaborador.perfilNome);
      case 1:
        return EntradaMercadoriasView(
          colaboradorId: widget.colaborador.id ?? 0,
          perfilUsuario: widget.colaborador.perfilNome,
        );
      case 2:
        return MaquinasArcadeView(
          perfilUsuario: widget.colaborador.perfilNome,
        );
      case 3:
        return ConsultaEstoqueView(
          perfilUsuario: widget.colaborador.perfilNome,
          onIrParaEntradaMercadoria: () => setState(() => _selectedIndex = 1),
        );
      case 4:
        return const _EmBreveModuloView(
          titulo: 'RELATÓRIOS GERENCIAIS',
          descricao:
              'Faturamento por período, giro de produtos e desempenho das máquinas.',
          icone: Icons.bar_chart_rounded,
        );
      case 5:
        return HistoricoMovimentacaoView(
          colaborador: widget.colaborador,
        );
      default:
        return ProdutosView(perfilUsuario: widget.colaborador.perfilNome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    const destinations = [
      NavigationRailDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2_rounded, color: Color(0xFF00E5FF)),
        label: Text('Produtos'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.warehouse_outlined),
        selectedIcon: Icon(Icons.warehouse_rounded, color: Color(0xFF00E5FF)),
        label: Text('Estoque'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.videogame_asset_outlined),
        selectedIcon:
            Icon(Icons.videogame_asset_rounded, color: Color(0xFF00E5FF)),
        label: Text('Máquinas'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.notifications_active_outlined),
        selectedIcon: Icon(
          Icons.notifications_active_rounded,
          color: Color(0xFFFFE600),
        ),
        label: Text('Alertas'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.bar_chart_outlined),
        selectedIcon: Icon(Icons.bar_chart_rounded, color: Color(0xFF00E5FF)),
        label: Text('Relatórios'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history_rounded, color: Color(0xFF00E5FF)),
        label: Text('Histórico'),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0718),
      appBar: AppBar(
        backgroundColor: const Color(0xFF140D26),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.sports_esports_rounded, color: Color(0xFFFF2A85)),
            const SizedBox(width: 10),
            const Text(
              'FLIPERAMA_TI',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.4,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.6),
                ),
              ),
              child: const Text(
                'GERÊNCIA',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  'Olá, ${widget.colaborador.nomeCompleto}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Sair',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF2A85)),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              backgroundColor: const Color(0xFF140D26),
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              labelType: NavigationRailLabelType.all,
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFF00E5FF),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
              indicatorColor: const Color(0xFF00E5FF).withValues(alpha: 0.16),
              destinations: destinations,
            ),
          if (isWide)
            const VerticalDivider(
              thickness: 1,
              width: 1,
              color: Colors.white12,
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              backgroundColor: const Color(0xFF140D26),
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              indicatorColor: const Color(0xFF00E5FF).withValues(alpha: 0.16),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded),
                  label: 'Produtos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.warehouse_outlined),
                  selectedIcon: Icon(Icons.warehouse_rounded),
                  label: 'Estoque',
                ),
                NavigationDestination(
                  icon: Icon(Icons.videogame_asset_outlined),
                  selectedIcon: Icon(Icons.videogame_asset_rounded),
                  label: 'Máquinas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_active_outlined),
                  selectedIcon: Icon(Icons.notifications_active_rounded),
                  label: 'Alertas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart_rounded),
                  label: 'Relatórios',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history_rounded),
                  label: 'Histórico',
                ),
              ],
            ),
    );
  }
}

class _EmBreveModuloView extends StatelessWidget {
  final String titulo;
  final String descricao;
  final IconData icone;

  const _EmBreveModuloView({
    required this.titulo,
    required this.descricao,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 52, color: const Color(0xFF00E5FF)),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFF2A85),
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              descricao,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}