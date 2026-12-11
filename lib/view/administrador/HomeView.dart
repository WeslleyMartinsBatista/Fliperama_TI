import 'package:flutter/material.dart';

import '../../model/ColaboradorModel.dart';
import '../../service/LoginService.dart';
import '../LoginView.dart';
import '../gerente/ConsultaEstoqueView.dart';
import '../gerente/EntradaMercadoriasView.dart';
import '../gerente/MaquinasArcadeView.dart';
import '../gerente/ProdutosView.dart';
import 'ColaboradoresView.dart';
import 'FichasCaixaView.dart';
import 'MaquinasView.dart';
import 'PainelView.dart';
import '../HistoricoMovimentacaoView.dart';

class HomeView extends StatefulWidget {
  final ColaboradorModel? colaborador;

  const HomeView({super.key, this.colaborador});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _loginService = LoginService();
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _machines = [
    {
      'id': 'ARC-01',
      'name': 'Street Fighter II CE',
      'status': 'Online',
      'tokens': 2,
      'revenueToday': 148.00,
      'active': true,
    },
    {
      'id': 'ARC-02',
      'name': 'The King of Fighters 98',
      'status': 'Online',
      'tokens': 2,
      'revenueToday': 192.00,
      'active': true,
    },
    {
      'id': 'ARC-03',
      'name': 'Metal Slug X',
      'status': 'Manutenção',
      'tokens': 1,
      'revenueToday': 64.00,
      'active': false,
    },
    {
      'id': 'ARC-04',
      'name': 'Pac-Man Classic',
      'status': 'Online',
      'tokens': 1,
      'revenueToday': 115.00,
      'active': true,
    },
  ];

  final List<Map<String, dynamic>> _recentTransactions = [
    {
      'player': 'player1@arcade.com',
      'action': 'Compra de 20 Fichas',
      'value': 'R\$ 40,00',
      'time': '14:20',
    },
    {
      'player': 'ken_masters@arcade.com',
      'action': 'Compra de 10 Fichas',
      'value': 'R\$ 20,00',
      'time': '13:55',
    },
    {
      'player': 'chunli_88@arcade.com',
      'action': 'Crédito Bônus (ADM)',
      'value': '+5 Fichas',
      'time': '13:10',
    },
  ];

  void _toggleMachine(int index, bool value) {
    setState(() {
      _machines[index]['active'] = value;
      _machines[index]['status'] = value ? 'Online' : 'Manutenção';
    });
  }

  Future<void> _handleLogout() async {
    await _loginService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 1:
        return MaquinasView(
          machines: _machines,
          onToggleMachine: _toggleMachine,
        );
      case 2:
        return FichasCaixaView(transactions: _recentTransactions);
      case 3:
        return const ColaboradoresView();
      case 4:
        return ProdutosView(
          perfilUsuario: widget.colaborador?.perfilNome ?? 'administrador',
        );
      case 5:
        return EntradaMercadoriasView(
          colaboradorId: widget.colaborador?.id ?? 0,
          perfilUsuario: widget.colaborador?.perfilNome ?? 'administrador',
        );
      case 6:
        return MaquinasArcadeView(
          perfilUsuario: widget.colaborador?.perfilNome ?? 'administrador',
        );
      case 7:
        return ConsultaEstoqueView(
          perfilUsuario: widget.colaborador?.perfilNome ?? 'administrador',
          onIrParaEntradaMercadoria: () => setState(() => _selectedIndex = 5),
        );
      case 8:
        return HistoricoMovimentacaoView(
          colaborador: widget.colaborador,
        );
      default:
        return PainelView(
          machines: _machines,
          recentTransactions: _recentTransactions,
          onToggleMachine: _toggleMachine,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminEmail = widget.colaborador?.email ??
        _loginService.currentUser?.email ??
        'admin@arcade.com';
    final isWide = MediaQuery.of(context).size.width >= 800;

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
              'ARCADE ADMIN',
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
                'ADMINISTRADOR',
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
          if (isWide)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  adminEmail,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Sair do sistema',
            onPressed: _handleLogout,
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
              selectedIconTheme: const IconThemeData(color: Color(0xFF00E5FF)),
              selectedLabelTextStyle: const TextStyle(color: Color(0xFF00E5FF)),
              unselectedIconTheme: const IconThemeData(color: Colors.white54),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white54),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Painel'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.videogame_asset_outlined),
                  selectedIcon: Icon(Icons.videogame_asset),
                  label: Text('Máquinas'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.monetization_on_outlined),
                  selectedIcon: Icon(Icons.monetization_on),
                  label: Text('Fichas/Caixa'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups),
                  label: Text('Colaboradores'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: Text('Produtos'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.warehouse_outlined),
                  selectedIcon: Icon(Icons.warehouse),
                  label: Text('Estoque'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports),
                  label: Text('Arcade RF-04'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.notifications_active_outlined),
                  selectedIcon: Icon(Icons.notifications_active),
                  label: Text('Alertas RF-05'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: Text('Histórico'),
                ),
              ],
            ),
          Expanded(child: _buildCurrentPage()),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              backgroundColor: const Color(0xFF140D26),
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Painel',
                ),
                NavigationDestination(
                  icon: Icon(Icons.videogame_asset_outlined),
                  label: 'Máquinas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.monetization_on_outlined),
                  label: 'Caixa',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  label: 'Colaboradores',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: 'Produtos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.warehouse_outlined),
                  label: 'Estoque',
                ),
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  label: 'Arcade RF-04',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_active_outlined),
                  label: 'Alertas RF-05',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  label: 'Histórico',
                ),
              ],
            ),
    );
  }
}