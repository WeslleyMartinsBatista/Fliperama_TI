import 'package:flutter/material.dart';

import '../../controller/PdvController.dart';

class PdvView extends StatefulWidget {
  final int operadorId;
  final PdvController? controller;

  const PdvView({
    super.key,
    required this.operadorId,
    this.controller,
  });

  @override
  State<PdvView> createState() => _PdvViewState();
}

class _PdvViewState extends State<PdvView> {
  late final PdvController _controller;
  late final bool _ownsController;

  final _buscaController = TextEditingController();
  final _descontoController = TextEditingController(text: '0.00');
  final _recebidoController = TextEditingController(text: '0.00');

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? PdvController();
    if (_ownsController && widget.operadorId > 0) {
      _controller.inicializar(widget.operadorId);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    _buscaController.dispose();
    _descontoController.dispose();
    _recebidoController.dispose();
    super.dispose();
  }

  double _parseNumero(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.')) ?? 0.0;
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

  void _limparCamposCarrinho() {
    _controller.limparCarrinho();
    _descontoController.text = '0.00';
    _recebidoController.text = '0.00';
  }

  Future<void> _finalizarVenda() async {
    if (_controller.isFinalizando) return;

    if (_controller.caixaAberto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O caixa está fechado. Abra o turno para vender.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_controller.carrinho.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione fichas ou produtos ao carrinho para vender.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final totalAntes = _controller.valorTotal;
    final formaAntes = _controller.formaPagamento;

    final vendaId = await _controller.finalizarVenda(widget.operadorId);
    if (!mounted) return;

    if (vendaId != null) {
      _descontoController.text = '0.00';
      _recebidoController.text = '0.00';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Venda #$vendaId confirmada (R\$ ${totalAntes.toStringAsFixed(2)}) via ${formaAntes.toUpperCase()}',
          ),
          backgroundColor: const Color(0xFF00E5FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_controller.errorMessage!),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final vendas = _controller.vendasRegistradas;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildCatalogoCard()),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _buildCarrinhoCard()),
                  ],
                )
              else ...[
                _buildCatalogoCard(),
                const SizedBox(height: 16),
                _buildCarrinhoCard(),
              ],
              const SizedBox(height: 24),
              const Text(
                'VENDAS REGISTRADAS NO CAIXA',
                style: TextStyle(
                  color: Color(0xFFFFE600),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              if (vendas.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Nenhuma venda registrada neste caixa ainda.',
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              else
                ...vendas.map((sale) {
                  return Card(
                    color: const Color(0xFF140D26),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.receipt_long,
                        color: Color(0xFF00E5FF),
                      ),
                      title: Text(
                        'Venda #${sale['id']} • ${sale['resumo']}',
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
        );
      },
    );
  }

  Widget _buildCatalogoCard() {
    final itens = _controller.produtosFiltrados;

    return Card(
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
              'FICHAS E PRODUTOS DISPONÍVEIS',
              style: TextStyle(
                color: Color(0xFF00E5FF),
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _buscaController,
              onChanged: _controller.setSearchQuery,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Buscar ficha ou produto',
                hintText: 'ficha, refrigerante, salgadinho...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFFFFE600),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Nenhum produto ativo com preço de venda encontrado.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: itens.length,
                itemBuilder: (context, index) {
                  final p = itens[index];
                  final semSaldo = p.saldoAtual <= 0;

                  return InkWell(
                    onTap: semSaldo
                        ? null
                        : () => _controller.adicionarAoCarrinho(p),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0718),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: semSaldo
                              ? Colors.white12
                              : const Color(0xFFFF2A85).withValues(alpha: 0.55),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                p.codigoInterno.toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Est: ${p.saldoAtual.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: semSaldo
                                      ? Colors.redAccent
                                      : Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            p.nome,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: semSaldo ? Colors.white38 : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'R\$ ${p.precoVenda.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: semSaldo
                                  ? Colors.white38
                                  : const Color(0xFFFFE600),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarrinhoCard() {
    final itens = _controller.carrinho;
    final isDinheiro = _controller.formaPagamento == 'dinheiro';

    return Card(
      color: const Color(0xFF140D26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFFF2A85).withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'CARRINHO DE VENDA',
                  style: TextStyle(
                    color: Color(0xFFFF2A85),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                if (itens.isNotEmpty)
                  TextButton(
                    onPressed: _limparCamposCarrinho,
                    child: const Text('Limpar'),
                  ),
              ],
            ),
            const Divider(color: Colors.white12),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Selecione fichas ou produtos ao lado para montar a venda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itens.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white10, height: 8),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.produto.nome,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '${item.quantidade.toStringAsFixed(0)} x R\$ ${item.precoUnitario.toStringAsFixed(2)} = R\$ ${item.subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _controller.alterarQuantidade(
                          item.produto.id!,
                          -1,
                        ),
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                      Text(
                        item.quantidade.toStringAsFixed(0),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _controller.alterarQuantidade(
                          item.produto.id!,
                          1,
                        ),
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Color(0xFF00E5FF),
                          size: 20,
                        ),
                      ),
                    ],
                  );
                },
              ),
            const Divider(color: Colors.white12),
            const Text(
              'Forma de Pagamento',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: ['PIX', 'Dinheiro', 'Débito', 'Crédito'].map((method) {
                final dbCode = _normalizarFormaPagamento(method);
                final selected = _controller.formaPagamento == dbCode;
                return ChoiceChip(
                  label: Text(method),
                  selected: selected,
                  selectedColor: const Color(0xFF00E5FF),
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : Colors.white,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) {
                    _controller.setFormaPagamento(dbCode);
                    if (dbCode != 'dinheiro') {
                      _controller.setValorRecebido(_controller.valorTotal);
                      _recebidoController.text =
                          _controller.valorTotal.toStringAsFixed(2);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _descontoController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Desconto (R\$)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) =>
                        _controller.setDesconto(_parseNumero(v)),
                  ),
                ),
                if (isDinheiro) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _recebidoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Recebido (R\$)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) =>
                          _controller.setValorRecebido(_parseNumero(v)),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'SUBTOTAL:',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  'R\$ ${_controller.subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            if (isDinheiro) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TROCO:',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    'R\$ ${_controller.troco.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFF00E5FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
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
                  'R\$ ${_controller.valorTotal.toStringAsFixed(2)}',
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
              onPressed: _controller.isFinalizando ? null : _finalizarVenda,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _controller.isFinalizando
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
    );
  }
}