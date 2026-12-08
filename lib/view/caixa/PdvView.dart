import 'package:flutter/material.dart';

import '../../controller/PdvController.dart';

class PdvView extends StatefulWidget {
  final int operadorId;

  const PdvView({
    super.key,
    required this.operadorId,
  });

  @override
  State<PdvView> createState() => _PdvViewState();
}

class _PdvViewState extends State<PdvView> {
  final PdvController _controller = PdvController();
  final TextEditingController _saldoInicialCtrl =
      TextEditingController(text: '100.00');
  final TextEditingController _descontoCtrl =
      TextEditingController(text: '0.00');
  final TextEditingController _recebidoCtrl =
      TextEditingController(text: '0.00');

  @override
  void initState() {
    super.initState();
    _controller.inicializar(widget.operadorId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _saldoInicialCtrl.dispose();
    _descontoCtrl.dispose();
    _recebidoCtrl.dispose();
    super.dispose();
  }

  double _parseNum(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0.0;

  Future<void> _abrirCaixa() async {
    final ok = await _controller.abrirCaixa(
      operadorId: widget.operadorId,
      saldoInicial: _parseNum(_saldoInicialCtrl.text),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Caixa aberto com sucesso!')),
      );
    }
  }

  Future<void> _finalizarVenda() async {
    final vendaId = await _controller.finalizarVenda(widget.operadorId);
    if (!mounted) return;
    if (vendaId != null) {
      _descontoCtrl.text = '0.00';
      _recebidoCtrl.text = '0.00';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF00E5FF),
          content: Text(
            'VENDA #$vendaId REGISTRADA COM SUCESSO!',
            style: const TextStyle(
              color: Color(0xFF0B0718),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.caixaAberto == null) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: const Color(0xFF140D26),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF00E5FF)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.point_of_sale_rounded,
                        size: 48,
                        color: Color(0xFFFF2A85),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'ABERTURA DE CAIXA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Informe o fundo de troco inicial para liberar o PDV.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _saldoInicialCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Saldo Inicial (R\$)',
                          labelStyle: TextStyle(color: Colors.white70),
                          prefixIcon: Icon(
                            Icons.attach_money,
                            color: Color(0xFFFFE600),
                          ),
                        ),
                      ),
                      if (_controller.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _controller.errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF2A85),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed:
                            _controller.isFinalizando ? null : _abrirCaixa,
                        icon: const Icon(Icons.lock_open_rounded),
                        label: const Text(
                          'ABRIR CAIXA E INICIAR PDV',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final isWide = MediaQuery.of(context).size.width >= 900;
        final catalogoWidget = _buildCatalogo();
        final carrinhoWidget = _buildCarrinho();

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: catalogoWidget),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: carrinhoWidget),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(height: 360, child: catalogoWidget),
            const SizedBox(height: 16),
            carrinhoWidget,
          ],
        );
      },
    );
  }

  Widget _buildCatalogo() {
    final produtos = _controller.produtosFiltrados;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF140D26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PDV • CAIXA #${_controller.caixaAberto!.id}',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 1.1,
                ),
              ),
              IconButton(
                tooltip: 'Atualizar catálogo',
                onPressed: () => _controller.inicializar(widget.operadorId),
                icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: _controller.setSearchQuery,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Buscar ficha, bebida, snack ou código...',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
              filled: true,
              fillColor: const Color(0xFF0B0718),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: produtos.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum produto disponível para venda.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 230,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.35,
                    ),
                    itemCount: produtos.length,
                    itemBuilder: (context, index) {
                      final p = produtos[index];
                      final semEstoque = p.saldoAtual <= 0;

                      return InkWell(
                        onTap: semEstoque
                            ? null
                            : () => _controller.adicionarAoCarrinho(p),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0718),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: semEstoque
                                  ? Colors.white12
                                  : const Color(0xFFFF2A85)
                                      .withValues(alpha: 0.55),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                      color: semEstoque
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
                                  color: semEstoque
                                      ? Colors.white38
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'R\$ ${p.precoVenda.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: semEstoque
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
          ),
        ],
      ),
    );
  }

  Widget _buildCarrinho() {
    final itens = _controller.carrinho;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF140D26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFF2A85).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CUPOM ATUAL (${_controller.totalItensCarrinho} itens)',
                style: const TextStyle(
                  color: Color(0xFFFF2A85),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 1.1,
                ),
              ),
              if (itens.isNotEmpty)
                TextButton(
                  onPressed: () {
                    _controller.limparCarrinho();
                    _descontoCtrl.text = '0.00';
                    _recebidoCtrl.text = '0.00';
                  },
                  child: const Text('Limpar'),
                ),
            ],
          ),
          const Divider(color: Colors.white12),
          SizedBox(
            height: 210,
            child: itens.isEmpty
                ? const Center(
                    child: Text(
                      'Clique nos produtos ao lado para lançar no cupom.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  )
                : ListView.separated(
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
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.white70,
                              size: 20,
                            ),
                            onPressed: () => _controller.alterarQuantidade(
                              item.produto.id!,
                              -1,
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
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF00E5FF),
                              size: 20,
                            ),
                            onPressed: () => _controller.alterarQuantidade(
                              item.produto.id!,
                              1,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          const Divider(color: Colors.white12),
          DropdownButtonFormField<String>(
            value: _controller.formaPagamento,
            dropdownColor: const Color(0xFF140D26),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Forma de Pagamento',
              labelStyle: TextStyle(color: Colors.white70),
            ),
            items: const [
              DropdownMenuItem(value: 'dinheiro', child: Text('Dinheiro')),
              DropdownMenuItem(value: 'pix', child: Text('PIX')),
              DropdownMenuItem(
                value: 'cartao_debito',
                child: Text('Cartão de Débito'),
              ),
              DropdownMenuItem(
                value: 'cartao_credito',
                child: Text('Cartão de Crédito'),
              ),
            ],
            onChanged: (val) {
              if (val != null) _controller.setFormaPagamento(val);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _descontoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Desconto (R\$)',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  onChanged: (v) => _controller.setDesconto(_parseNum(v)),
                ),
              ),
              if (_controller.formaPagamento == 'dinheiro') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _recebidoCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Recebido (R\$)',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                    onChanged: (v) =>
                        _controller.setValorRecebido(_parseNum(v)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal:', style: TextStyle(color: Colors.white70)),
              Text(
                'R\$ ${_controller.subtotal.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          if (_controller.formaPagamento == 'dinheiro')
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Troco:', style: TextStyle(color: Colors.white70)),
                Text(
                  'R\$ ${_controller.troco.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL A PAGAR:',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                'R\$ ${_controller.valorTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFFE600),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          if (_controller.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _controller.errorMessage!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A85),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _controller.isFinalizando ? null : _finalizarVenda,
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
              'FINALIZAR VENDA (RF-06)',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
          ),
        ],
      ),
    );
  }
}