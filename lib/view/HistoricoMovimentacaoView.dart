import 'package:flutter/material.dart';

import '../controller/HistoricoMovimentacaoController.dart';
import '../model/ColaboradorModel.dart';

class HistoricoMovimentacaoView extends StatefulWidget {
  final ColaboradorModel? colaborador;
  final int? caixaIdAtivo;

  const HistoricoMovimentacaoView({
    super.key,
    required this.colaborador,
    this.caixaIdAtivo,
  });

  @override
  State<HistoricoMovimentacaoView> createState() =>
      _HistoricoMovimentacaoViewState();
}

class _HistoricoMovimentacaoViewState
    extends State<HistoricoMovimentacaoView> {
  final _controller = HistoricoMovimentacaoController();
  final _buscaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.carregarHistorico(
      colaborador: widget.colaborador,
      caixaIdAtivo: widget.caixaIdAtivo,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _buscaCtrl.dispose();
    super.dispose();
  }

  String _formatarData(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year.toString();
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final perfilLabel =
        (widget.colaborador?.perfilNome ?? 'usuario').toUpperCase();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final lista = _controller.itensFiltrados;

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
                      Text(
                        'HISTÓRICO DE MOVIMENTAÇÕES • $perfilLabel',
                        style: const TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Atualizar histórico',
                        onPressed: () => _controller.carregarHistorico(
                          colaborador: widget.colaborador,
                          caixaIdAtivo: widget.caixaIdAtivo,
                        ),
                        icon: const Icon(
                          Icons.refresh,
                          color: Color(0xFFFFE600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _buscaCtrl,
                    onChanged: _controller.setSearchQuery,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Filtrar por produto, motivo, venda ou responsável',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFFFFE600),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_controller.itens.any((e) => e.origem == 'caixa') &&
                      _controller.itens.any((e) => e.origem == 'estoque')) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Todos'),
                          selected: _controller.filtroOrigem == 'todos',
                          selectedColor: const Color(0xFF00E5FF),
                          onSelected: (_) =>
                              _controller.setFiltroOrigem('todos'),
                        ),
                        ChoiceChip(
                          label: const Text('Estoque'),
                          selected: _controller.filtroOrigem == 'estoque',
                          selectedColor: const Color(0xFF00E5FF),
                          onSelected: (_) =>
                              _controller.setFiltroOrigem('estoque'),
                        ),
                        ChoiceChip(
                          label: const Text('Caixa'),
                          selected: _controller.filtroOrigem == 'caixa',
                          selectedColor: const Color(0xFF00E5FF),
                          onSelected: (_) =>
                              _controller.setFiltroOrigem('caixa'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_controller.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _controller.errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    )
                  else if (lista.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Nenhuma movimentação encontrada para este perfil.',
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
                        final item = lista[index];
                        final isSaidaOuEstorno = item.tipo.contains('saida') ||
                            item.tipo.contains('estorno');
                        final dataStr = _formatarData(item.dataHora);

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            item.origem == 'caixa'
                                ? Icons.account_balance_wallet_outlined
                                : (isSaidaOuEstorno
                                    ? Icons.swap_horiz_rounded
                                    : Icons.inventory_2_outlined),
                            color: isSaidaOuEstorno
                                ? const Color(0xFFFF2A85)
                                : const Color(0xFF00E5FF),
                          ),
                          title: Text(
                            item.titulo,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (item.subtitulo.isNotEmpty) item.subtitulo,
                              if (item.responsavel != null &&
                                  item.responsavel!.isNotEmpty)
                                'Por: ${item.responsavel}',
                              if (dataStr.isNotEmpty) dataStr,
                            ].join(' • '),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            item.detalheValor,
                            style: const TextStyle(
                              color: Color(0xFFFFE600),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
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