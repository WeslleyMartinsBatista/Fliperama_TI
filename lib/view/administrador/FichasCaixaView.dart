import 'package:flutter/material.dart';

class FichasCaixaView extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;
  final bool embedded;

  const FichasCaixaView({
    super.key,
    required this.transactions,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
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
        ...transactions.map((tx) {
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
}