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
  final _playerEmailController = TextEditingController();

  static const double _tokenUnitPrice = 2.00;
  int _selectedTokens = 10;
  String _paymentMethod = 'PIX';
  bool _caixaAberto = true;

  double _totalCashShift = 280.00;
  int _tokensSoldShift = 140;

  final List<Map<String, dynamic>> _shiftSales = [
    {
      'player': 'ryu_arcade@arcade.com',
      'tokens': 10,
      'amount': 20.00,
      'method': 'PIX',
      'time': '14:15',
    },
    {
      'player': 'elena_97@arcade.com',
      'tokens': 25,
      'amount': 50.00,
      'method': 'Dinheiro',
      'time': '13:48',
    },
    {
      'player': 'terry_bogard@arcade.com',
      'tokens': 5,
      'amount': 10.00,
      'method': 'Débito',
      'time': '13:12',
    },
  ];

  @override
  void dispose() {
    _playerEmailController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    await _loginService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  void _registerSale() {
    if (!_caixaAberto) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O caixa está fechado. Abra o turno para vender.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final player = _playerEmailController.text.trim().isEmpty
        ? 'balcao_avulso@arcade.com'
        : _playerEmailController.text.trim();
    final total = _selectedTokens * _tokenUnitPrice;

    setState(() {
      _shiftSales.insert(0, {
        'player': player,
        'tokens': _selectedTokens,
        'amount': total,
        'method': _paymentMethod,
        'time': 'Agora',
      });
      _totalCashShift += total;
      _tokensSoldShift += _selectedTokens;
      _playerEmailController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Venda registrada: $_selectedTokens fichas (R\$ ${total.toStringAsFixed(2)}) via $_paymentMethod',
        ),
        backgroundColor: const Color(0xFF00E5FF),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final operatorEmail =
        _loginService.currentUser?.email ?? 'caixa@arcade.com';
    final totalSale = _selectedTokens * _tokenUnitPrice;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0718),
      appBar: AppBar(
        backgroundColor: const Color(0xFF140D26),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.point_of_sale_rounded, color: Color(0xFF00E5FF)),
            const SizedBox(width: 10),
            const Text(
              'ARCADE CAIXA',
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
                color: _caixaAberto
                    ? const Color(0xFF00E5FF).withValues(alpha: 0.15)
                    : Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _caixaAberto ? const Color(0xFF00E5FF) : Colors.red,
                ),
              ),
              child: Text(
                _caixaAberto ? 'CAIXA ABERTO' : 'CAIXA FECHADO',
                style: TextStyle(
                  color: _caixaAberto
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
          TextButton.icon(
            onPressed: () => setState(() => _caixaAberto = !_caixaAberto),
            icon: Icon(
              _caixaAberto ? Icons.lock_outline : Icons.lock_open,
              color: const Color(0xFFFFE600),
              size: 18,
            ),
            label: Text(
              _caixaAberto ? 'Fechar Caixa' : 'Abrir Caixa',
              style: const TextStyle(color: Color(0xFFFFE600)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text(
                operatorEmail,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF2A85)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildSummaryTile(
                  label: 'Total no Turno',
                  value: 'R\$ ${_totalCashShift.toStringAsFixed(2)}',
                  color: const Color(0xFF00E5FF),
                ),
                _buildSummaryTile(
                  label: 'Fichas Vendidas',
                  value: '$_tokensSoldShift',
                  color: const Color(0xFFFFE600),
                ),
                _buildSummaryTile(
                  label: 'Valor Unitário da Ficha',
                  value: 'R\$ ${_tokenUnitPrice.toStringAsFixed(2)}',
                  color: const Color(0xFFFF2A85),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              color: const Color(0xFF140D26),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.45),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'VENDA RÁPIDA DE FICHAS',
                      style: TextStyle(
                        color: Color(0xFF00E5FF),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _playerEmailController,
                      decoration: InputDecoration(
                        labelText: 'E-mail ou Apelido do Jogador (opcional)',
                        hintText: 'player1@arcade.com',
                        prefixIcon: const Icon(
                          Icons.person_search_outlined,
                          color: Color(0xFFFFE600),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pacote de Fichas',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [5, 10, 20, 50].map((qty) {
                        final selected = _selectedTokens == qty;
                        return ChoiceChip(
                          label: Text('$qty Fichas'),
                          selected: selected,
                          selectedColor: const Color(0xFFFF2A85),
                          onSelected: (_) =>
                              setState(() => _selectedTokens = qty),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Forma de Pagamento',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: ['PIX', 'Dinheiro', 'Débito', 'Crédito'].map((
                        method,
                      ) {
                        final selected = _paymentMethod == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: selected,
                          selectedColor: const Color(0xFF00E5FF),
                          labelStyle: TextStyle(
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) =>
                              setState(() => _paymentMethod = method),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL A COBRAR:',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'R\$ ${totalSale.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFFFFE600),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _registerSale,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF2A85),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text(
                        'CONFIRMAR VENDA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'REGISTROS DO TURNO ATUAL',
              style: TextStyle(
                color: Color(0xFFFFE600),
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            ..._shiftSales.map((sale) {
              return Card(
                color: const Color(0xFF140D26),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.receipt_long,
                    color: Color(0xFF00E5FF),
                  ),
                  title: Text(
                    '${sale['tokens']} fichas • ${sale['player']}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${sale['method']} • ${sale['time']}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  trailing: Text(
                    'R\$ ${(sale['amount'] as double).toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFFFE600),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF140D26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
