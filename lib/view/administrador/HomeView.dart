import 'package:flutter/material.dart';

import '../../service/LoginService.dart';
import '../LoginView.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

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

  final List<Map<String, String>> _recentTransactions = [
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

  Future<void> _handleLogout() async {
    await _loginService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  void _showAddCreditDialog() {
    final emailCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: '10');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF140D26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF00E5FF), width: 1),
        ),
        title: const Text(
          'INSERIR CRÉDITOS (ADM)',
          style: TextStyle(
            color: Color(0xFF00E5FF),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(
                labelText: 'E-mail do Jogador',
                hintText: 'player1@arcade.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade de Fichas',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A85),
            ),
            onPressed: () {
              if (emailCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _recentTransactions.insert(0, {
                    'player': emailCtrl.text.trim(),
                    'action': 'Crédito Manual (${amountCtrl.text} Fichas)',
                    'value': '+${amountCtrl.text} Fichas',
                    'time': 'Agora',
                  });
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminEmail = _loginService.currentUser?.email ?? 'admin@arcade.com';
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
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: Text('Jogadores'),
                ),
              ],
            ),
          Expanded(child: _buildBodyContent()),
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
                  icon: Icon(Icons.people_outline),
                  label: 'Jogadores',
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCreditDialog,
        backgroundColor: const Color(0xFFFF2A85),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text(
          'INSERIR FICHAS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 1:
        return _buildMachinesSection();
      case 2:
        return _buildFinanceSection();
      case 3:
        return _buildPlayersSection();
      default:
        return _buildDashboardOverview();
    }
  }

  Widget _buildDashboardOverview() {
    final activeCount = _machines.where((m) => m['active'] == true).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RESUMO OPERACIONAL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildKpiCard(
                title: 'Faturamento Hoje',
                value: 'R\$ 519,00',
                icon: Icons.attach_money_rounded,
                accentColor: const Color(0xFF00E5FF),
              ),
              _buildKpiCard(
                title: 'Gabinetes Ativos',
                value: '$activeCount / ${_machines.length}',
                icon: Icons.videogame_asset_rounded,
                accentColor: const Color(0xFFFF2A85),
              ),
              _buildKpiCard(
                title: 'Fichas em Circulação',
                value: '342',
                icon: Icons.toll_rounded,
                accentColor: const Color(0xFFFFE600),
              ),
              _buildKpiCard(
                title: 'Alertas Manutenção',
                value: '${_machines.length - activeCount}',
                icon: Icons.build_circle_outlined,
                accentColor: Colors.orangeAccent,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildMachinesSection(embedded: true),
          const SizedBox(height: 28),
          _buildFinanceSection(embedded: true),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF140D26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: accentColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildMachinesSection({bool embedded = false}) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CONTROLE DE GABINETES',
          style: TextStyle(
            color: Color(0xFF00E5FF),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        ..._machines.map((machine) {
          final isActive = machine['active'] as bool;
          return Card(
            color: const Color(0xFF140D26),
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isActive
                    ? const Color(0xFF00E5FF).withValues(alpha: 0.3)
                    : Colors.orange.withValues(alpha: 0.5),
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isActive
                    ? const Color(0xFF00E5FF).withValues(alpha: 0.15)
                    : Colors.orange.withValues(alpha: 0.15),
                child: Icon(
                  isActive ? Icons.sports_esports : Icons.handyman,
                  color: isActive ? const Color(0xFF00E5FF) : Colors.orange,
                ),
              ),
              title: Text(
                '${machine['id']} • ${machine['name']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'Custo: ${machine['tokens']} ficha(s)  |  Receita hoje: R\$ ${(machine['revenueToday'] as double).toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              trailing: Switch(
                value: isActive,
                activeThumbColor: const Color(0xFF00E5FF),
                onChanged: (val) {
                  setState(() {
                    machine['active'] = val;
                    machine['status'] = val ? 'Online' : 'Manutenção';
                  });
                },
              ),
            ),
          );
        }),
      ],
    );

    if (embedded) return content;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: content,
    );
  }

  Widget _buildFinanceSection({bool embedded = false}) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ÚLTIMAS TRANSAÇÕES DE FICHAS',
          style: TextStyle(
            color: Color(0xFFFFE600),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        ..._recentTransactions.map((tx) {
          return Card(
            color: const Color(0xFF140D26),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.toll, color: Color(0xFFFFE600)),
              title: Text(
                tx['player'] ?? '',
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${tx['action']} • ${tx['time']}',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              trailing: Text(
                tx['value'] ?? '',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ],
    );

    if (embedded) return content;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: content,
    );
  }

  Widget _buildPlayersSection() {
    final players = [
      {'email': 'player1@arcade.com', 'credits': 24, 'banned': false},
      {'email': 'ken_masters@arcade.com', 'credits': 12, 'banned': false},
      {'email': 'bison_cheat@arcade.com', 'credits': 0, 'banned': true},
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'GERENCIAMENTO DE JOGADORES',
          style: TextStyle(
            color: Color(0xFFFF2A85),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        ...players.map((p) {
          final isBanned = p['banned'] as bool;
          return Card(
            color: const Color(0xFF140D26),
            child: ListTile(
              leading: Icon(
                isBanned ? Icons.block : Icons.person,
                color: isBanned ? Colors.redAccent : const Color(0xFF00E5FF),
              ),
              title: Text(
                p['email'] as String,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                'Saldo: ${p['credits']} fichas  •  Status: ${isBanned ? "Bloqueado" : "Ativo"}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              trailing: OutlinedButton(
                onPressed: () {},
                child: Text(isBanned ? 'Desbloquear' : 'Suspender'),
              ),
            ),
          );
        }),
      ],
    );
  }
}
