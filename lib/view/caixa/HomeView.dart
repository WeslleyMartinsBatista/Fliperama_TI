import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/ColaboradorModel.dart';
import '../../service/LoginService.dart';
import '../LoginView.dart';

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
  final _supabase = Supabase.instance.client;
  final _playerEmailController = TextEditingController();

  static const double _tokenUnitPrice = 3.00;
  int _selectedTokens = 10;
  String _paymentMethod = 'pix';
  bool _isLoading = true;
  bool _isSaving = false;

  int? _caixaId;
  bool _caixaAberto = false;
  double _totalCashShift = 0.0;
  int _tokensSoldShift = 0;
  List<Map<String, dynamic>> _shiftSales = [];

  @override
  void initState() {
    super.initState();
    _carregarTurnoSupabase();
  }

  @override
  void dispose() {
    _playerEmailController.dispose();
    super.dispose();
  }

  int _resolverOperadorId() {
    if (widget.colaborador?.id != null && widget.colaborador!.id! > 0) {
      return widget.colaborador!.id!;
    }
    return 0;
  }

  String _normalizarFormaPagamento(String uiMethod) {
    switch (uiMethod.toLowerCase()) {
      case 'pix':
        return 'pix';
      case 'dinheiro':
        return 'dinheiro';
      case 'débito':
      case 'debito':
        return 'cartao_debito';
      case 'crédito':
      case 'credito':
        return 'cartao_credito';
      default:
        return uiMethod.trim().toLowerCase();
    }
  }

  String _rotuloFormaPagamento(String dbMethod) {
    switch (dbMethod.toLowerCase()) {
      case 'pix':
        return 'PIX';
      case 'dinheiro':
        return 'Dinheiro';
      case 'cartao_debito':
        return 'Débito';
      case 'cartao_credito':
        return 'Crédito';
      default:
        return dbMethod.toUpperCase();
    }
  }

  Future<void> _carregarTurnoSupabase() async {
    setState(() => _isLoading = true);
    final operadorId = _resolverOperadorId();

    if (operadorId == 0) {
      setState(() {
        _isLoading = false;
        _caixaAberto = false;
      });
      return;
    }

    try {
      final caixasRows = await _supabase
          .from('caixas')
          .select('id, saldo_inicial, status')
          .eq('operador_id', operadorId)
          .eq('status', 'aberto')
          .order('aberto_em', ascending: false)
          .limit(1);

      final listaCaixas = caixasRows as List;
      if (listaCaixas.isEmpty) {
        setState(() {
          _caixaId = null;
          _caixaAberto = false;
          _totalCashShift = 0.0;
          _tokensSoldShift = 0;
          _shiftSales = [];
          _isLoading = false;
        });
        return;
      }

      final caixaMap = Map<String, dynamic>.from(listaCaixas.first);
      final caixaId = (caixaMap['id'] as num).toInt();

      final vendasRows = await _supabase
          .from('vendas')
          .select('''
            id,
            valor_total,
            criado_em,
            pagamentos_venda ( forma_pagamento ),
            itens_venda ( quantidade )
          ''')
          .eq('caixa_id', caixaId)
          .eq('status', 'concluida')
          .order('criado_em', ascending: false);

      double totalVendido = 0.0;
      int fichasVendidas = 0;
      final registros = <Map<String, dynamic>>[];

      for (final raw in (vendasRows as List)) {
        final v = Map<String, dynamic>.from(raw);
        final valor = (v['valor_total'] as num?)?.toDouble() ?? 0.0;
        totalVendido += valor;

        int qtdItens = 0;
        final itensList = v['itens_venda'] as List?;
        if (itensList != null) {
          for (final itemRaw in itensList) {
            final item = Map<String, dynamic>.from(itemRaw);
            qtdItens += ((item['quantidade'] as num?)?.toDouble() ?? 0.0).round();
          }
        }
        fichasVendidas += qtdItens;

        String formaDb = 'pix';
        final pagsList = v['pagamentos_venda'] as List?;
        if (pagsList != null && pagsList.isNotEmpty) {
          final pag = Map<String, dynamic>.from(pagsList.first);
          formaDb = (pag['forma_pagamento'] ?? 'pix').toString();
        }

        final dt = DateTime.tryParse(v['criado_em']?.toString() ?? '')?.toLocal();
        final hora = dt != null
            ? '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'
            : '--:--';

        registros.add({
          'player': 'Venda #${v['id']}',
          'tokens': qtdItens,
          'amount': valor,
          'method': _rotuloFormaPagamento(formaDb),
          'time': hora,
        });
      }

      setState(() {
        _caixaId = caixaId;
        _caixaAberto = true;
        _totalCashShift = totalVendido;
        _tokensSoldShift = fichasVendidas;
        _shiftSales = registros;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar turno do caixa: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _alternarEstadoCaixa() async {
    final operadorId = _resolverOperadorId();
    if (operadorId == 0 || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      if (_caixaAberto && _caixaId != null) {
        await _supabase
            .from('caixas')
            .update({
              'status': 'fechado',
              'fechado_em': DateTime.now().toUtc().toIso8601String(),
              'saldo_esperado': _totalCashShift,
            })
            .eq('id', _caixaId!);
      } else {
        await _supabase.from('caixas').insert({
          'operador_id': operadorId,
          'saldo_inicial': 0.00,
          'status': 'aberto',
        });
      }
      await _carregarTurnoSupabase();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar status do caixa: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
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

  Future<void> _registerSale() async {
    if (_isSaving) return;
    if (!_caixaAberto || _caixaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O caixa está fechado. Abra o turno para vender.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final operadorId = _resolverOperadorId();
    if (operadorId == 0) return;

    setState(() => _isSaving = true);

    try {
      final prodRows = await _supabase
          .from('produtos')
          .select('id, saldo_atual, preco_custo, preco_venda')
          .eq('codigo_interno', 'fch-001')
          .eq('situacao', 'ativo')
          .limit(1);

      final prodList = prodRows as List;
      if (prodList.isEmpty) {
        throw Exception('Produto de ficha (fch-001) não encontrado.');
      }

      final prod = Map<String, dynamic>.from(prodList.first);
      final produtoId = (prod['id'] as num).toInt();
      final saldoAtual = (prod['saldo_atual'] as num?)?.toDouble() ?? 0.0;
      final precoCusto = (prod['preco_custo'] as num?)?.toDouble() ?? 0.0;
      final precoVenda = (prod['preco_venda'] as num?)?.toDouble() ?? _tokenUnitPrice;

      if (saldoAtual < _selectedTokens) {
        throw Exception(
          'Saldo de fichas insuficiente (${saldoAtual.toStringAsFixed(0)} disponíveis).',
        );
      }

      final qtd = _selectedTokens.toDouble();
      final total = qtd * precoVenda;
      final formaDb = _normalizarFormaPagamento(_paymentMethod);

      final vendaCriada = await _supabase
          .from('vendas')
          .insert({
            'caixa_id': _caixaId!,
            'operador_id': operadorId,
            'subtotal': total,
            'desconto': 0.00,
            'valor_total': total,
            'troco': 0.00,
            'status': 'concluida',
          })
          .select('id')
          .single();

      final vendaId = (vendaCriada['id'] as num).toInt();

      await _supabase.from('itens_venda').insert({
        'venda_id': vendaId,
        'produto_id': produtoId,
        'quantidade': qtd,
        'preco_unitario': precoVenda,
        'subtotal_item': total,
      });

      await _supabase.from('pagamentos_venda').insert({
        'venda_id': vendaId,
        'forma_pagamento': formaDb,
        'valor': total,
      });

      await _supabase.from('movimentacoes_caixa').insert({
        'caixa_id': _caixaId!,
        'colaborador_id': operadorId,
        'venda_id': vendaId,
        'tipo_lancamento': 'entrada_venda',
        'forma_pagamento': formaDb,
        'valor': total,
        'justificativa': 'venda pdv #$vendaId',
      });

      await _supabase
          .from('produtos')
          .update({'saldo_atual': saldoAtual - qtd})
          .eq('id', produtoId);

      await _supabase.from('movimentacoes_estoque').insert({
        'produto_id': produtoId,
        'colaborador_id': operadorId,
        'tipo_movimentacao': 'saida',
        'motivo': 'venda pdv',
        'quantidade': qtd,
        'custo_unitario': precoCusto,
        'documento_referencia': 'venda-$vendaId',
      });

      _playerEmailController.clear();
      await _carregarTurnoSupabase();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Venda #$vendaId registrada: $_selectedTokens fichas (R\$ ${total.toStringAsFixed(2)}) via ${_rotuloFormaPagamento(formaDb)}',
          ),
          backgroundColor: const Color(0xFF00E5FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao registrar venda: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final operatorLabel = widget.colaborador?.nomeCompleto ??
        _loginService.currentUser?.email ??
        'caixa@arcade.com';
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
          IconButton(
            tooltip: 'Atualizar turno',
            onPressed: _isLoading ? null : _carregarTurnoSupabase,
            icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
          ),
          TextButton.icon(
            onPressed: _isSaving ? null : _alternarEstadoCaixa,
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
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                              labelText:
                                  'E-mail ou Apelido do Jogador (opcional)',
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
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13),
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
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            children: ['PIX', 'Dinheiro', 'Débito', 'Crédito']
                                .map((method) {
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
                            onPressed: _isSaving ? null : _registerSale,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFF2A85),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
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
                  if (_shiftSales.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Nenhuma venda registrada neste turno ainda.',
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  else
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
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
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