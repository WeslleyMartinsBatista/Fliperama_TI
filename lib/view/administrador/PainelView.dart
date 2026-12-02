import 'package:flutter/material.dart';

import 'FichasCaixaView.dart';
import 'MaquinasView.dart';

class PainelView extends StatelessWidget {
  final List<Map<String, dynamic>> machines;
  final List<Map<String, dynamic>> recentTransactions;
  final void Function(int index, bool value) onToggleMachine;

  const PainelView({
    super.key,
    required this.machines,
    required this.recentTransactions,
    required this.onToggleMachine,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = machines.where((m) => m['active'] == true).length;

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
                value: '$activeCount / ${machines.length}',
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
                value: '${machines.length - activeCount}',
                icon: Icons.build_circle_outlined,
                accentColor: Colors.orangeAccent,
              ),
            ],
          ),
          const SizedBox(height: 28),
          MaquinasView(
            machines: machines,
            onToggleMachine: onToggleMachine,
            embedded: true,
          ),
          const SizedBox(height: 28),
          FichasCaixaView(
            transactions: recentTransactions,
            embedded: true,
          ),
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
}