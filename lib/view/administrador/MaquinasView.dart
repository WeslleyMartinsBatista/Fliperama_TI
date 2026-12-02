import 'package:flutter/material.dart';

class MaquinasView extends StatelessWidget {
  final List<Map<String, dynamic>>  machines;
  final void Function(int index, bool value) onToggleMachine;
  final bool embedded;

  const MaquinasView({
    super.key,
    required this.machines,
    required this.onToggleMachine,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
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
        ...List.generate(machines.length, (index) {
          final machine = machines[index];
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
                onChanged: (val) => onToggleMachine(index, val),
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
}