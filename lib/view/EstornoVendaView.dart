import 'package:flutter/material.dart';

import '../controller/EstornoVendaController.dart';
import '../model/ColaboradorModel.dart';

class EstornoVendaView extends StatefulWidget {
  final ColaboradorModel? colaborador;
  final int? caixaId;

  const EstornoVendaView({
    super.key,
    required this.colaborador,
    this.caixaId,
  });

  @override
  State<EstornoVendaView> createState() => _EstornoVendaViewState();
}

class _EstornoVendaViewState extends State<EstornoVendaView> {
  final _controller = EstornoVendaController();
  final _buscaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.carregarVendas(caixaId: widget.caixaId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _buscaCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirDialogoEstorno(Map<String, dynamic> venda) async {
    final justificativaCtrl = TextEditingController();
    final vendaId = (venda['id'] as num).toInt();
    final total = (venda['valor_total'] as num?)?.toDouble() ?? 0.0;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF140D26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFFF2A85).withValues(alpha: 0.6),
            ),
          ),
          title: Text(
            'Estornar Venda #$vendaId',
            style: const TextStyle(color: Color(0xFFFF2A85)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Valor total: R\$ ${total.toStringAsFixed(2)}\n'
                'Os itens retornarão ao estoque e o estorno será lançado no caixa.',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: justificativaCtrl,
                autofocus: true,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Justificativa do cancelamento/estorno *',
                  hintText: 'ex.: cliente desistiu, erro de lançamento...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar Estorno'),
            ),
          ],
        );
      },
    );

    if (confirmado != true || !mounted) return;

    final ok = await _controller.estornarVenda(
      colaborador: widget.colaborador,
      vendaId: vendaId,
      justificativa: justificativaCtrl.text,
      caixaId: widget.caixaId,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF00E5FF),
          content: Text(
            'Venda #$vendaId cancelada e estornada com sucesso!',
            style: const TextStyle(
              color: Color(0xFF0B0718),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(_controller.errorMessage!),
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

        final lista = _controller.vendasFiltradas;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CANCELAMENTO E ESTORNO DE VENDAS (RF-09)',
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Atualizar',
                        onPressed: () =>
                            _controller.carregarVendas(caixaId: widget.caixaId),
                        icon: const Icon(
                          Icons.refresh,
                          color: Color(0xFFFFE600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _buscaCtrl,
                          onChanged: _controller.setSearchQuery,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Buscar por nº da venda ou operador',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFFFFE600),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilterChip(
                        label: const Text('Apenas concluídas'),
                        selected: _controller.apenasConcluidas,
                        selectedColor: const Color(0xFF00E5FF),
                        labelStyle: TextStyle(
                          color: _controller.apenasConcluidas
                              ? Colors.black
                              : Colors.white,
                        ),
                        onSelected: _controller.setApenasConcluidas,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (lista.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Nenhuma venda encontrada para os filtros atuais.',
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: lista.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: Colors.white10),
                      itemBuilder: (context, index) {
                        final v = lista[index];
                        final id = (v['id'] as num).toInt();
                        final total =
                            (v['valor_total'] as num?)?.toDouble() ?? 0.0;
                        final status = (v['status'] ?? '').toString();
                        final concluida = status.toLowerCase() == 'concluida';
                        final colab = (v['colaboradores']
                                as Map<String, dynamic>?)?['nome_completo']
                                ?.toString() ??
                            'Operador';
                        final itensCount =
                            (v['itens_venda'] as List?)?.length ?? 0;

                        return ListTile(
                          leading: Icon(
                            concluida
                                ? Icons.receipt_long
                                : Icons.cancel_outlined,
                            color: concluida
                                ? const Color(0xFFFFE600)
                                : Colors.redAccent,
                          ),
                          title: Text(
                            'Venda #$id • R\$ ${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Status: ${status.toUpperCase()} • $itensCount item(ns) • Operador: $colab',
                            style: TextStyle(
                              color: concluida
                                  ? Colors.white70
                                  : Colors.redAccent.shade100,
                              fontSize: 12,
                            ),
                          ),
                          trailing: concluida
                              ? OutlinedButton.icon(
                                  onPressed: _controller.isProcessing
                                      ? null
                                      : () => _abrirDialogoEstorno(v),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFFF2A85),
                                    side: const BorderSide(
                                      color: Color(0xFFFF2A85),
                                    ),
                                  ),
                                  icon: const Icon(Icons.undo, size: 16),
                                  label: const Text('Estornar'),
                                )
                              : const Text(
                                  'CANCELADA',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}