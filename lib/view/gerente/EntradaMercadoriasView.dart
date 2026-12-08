import 'package:flutter/material.dart';

import '../../controller/EntradaMercadoriaController.dart';
import 'EntradaMercadoriaDialog.dart';

class EntradaMercadoriasView extends StatefulWidget {
  final int colaboradorId;
  final String perfilUsuario;

  const EntradaMercadoriasView({
    super.key,
    required this.colaboradorId,
    this.perfilUsuario = 'gerente',
  });

  @override
  State<EntradaMercadoriasView> createState() => _EntradaMercadoriasViewState();
}

class _EntradaMercadoriasViewState extends State<EntradaMercadoriasView> {
  final EntradaMercadoriaController _controller = EntradaMercadoriaController();

  bool get _podeRegistrar {
    final perfil = widget.perfilUsuario.trim().toLowerCase();
    return perfil == 'gerente' || perfil == 'administrador';
  }

  @override
  void initState() {
    super.initState();
    _controller.carregarDados();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _abrirDialogEntrada() async {
    if (!_podeRegistrar) return;

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => EntradaMercadoriaDialog(
        colaboradorId: widget.colaboradorId,
        produtos: _controller.produtos,
        fornecedores: _controller.fornecedores,
        onSave: (entrada, produto, atualizarCusto) async {
          final ok = await _controller.salvarEntrada(
            entrada: entrada,
            produtoSelecionado: produto,
            atualizarPrecoCusto: atualizarCusto,
          );
          if (!mounted) return false;
          if (!ok && _controller.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_controller.errorMessage!)),
            );
          }
          return ok;
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrada de mercadoria registrada.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final lista = _controller.entradasFiltradas;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'ENTRADA DE MERCADORIAS (RF-03)',
                    style: TextStyle(
                      color: Color(0xFFFF2A85),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: _controller.carregarDados,
                  icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                ),
                const SizedBox(width: 8),
                if (_podeRegistrar)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE600),
                      foregroundColor: const Color(0xFF0B0718),
                    ),
                    onPressed: _abrirDialogEntrada,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text(
                      'Nova Entrada',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: _controller.setSearchQuery,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText:
                    'Buscar por produto, código, fornecedor, motivo ou NF...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
                filled: true,
                fillColor: const Color(0xFF140D26),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_controller.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_controller.errorMessage != null)
              Text(
                _controller.errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
              )
            else if (lista.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Nenhuma entrada de mercadoria registrada.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              ...lista.map((m) {
                return Card(
                  color: const Color(0xFF140D26),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                    ),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x2600E5FF),
                      child: Icon(
                        Icons.move_to_inbox_rounded,
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                    title: Text(
                      '+${m.quantidade.toStringAsFixed(3)} ${m.unidadeMedida ?? 'un'} • ${(m.codigoInterno ?? '').toUpperCase()} ${m.produtoNome ?? m.produtoId}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Fornecedor: ${m.fornecedorNome ?? '-'} • Motivo: ${m.motivo} • Doc: ${m.documentoReferencia ?? '-'}\nCusto Un: R\$ ${m.custoUnitario.toStringAsFixed(2)} • Total: R\$ ${m.valorTotal.toStringAsFixed(2)} • Resp: ${m.colaboradorNome ?? m.colaboradorId}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}