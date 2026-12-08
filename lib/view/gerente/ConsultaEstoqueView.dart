import 'package:flutter/material.dart';

import '../../controller/ConsultaEstoqueController.dart';
import '../../controller/ProdutoController.dart';
import '../../model/ProdutoModel.dart';
import 'ProdutoFormDialog.dart';

class ConsultaEstoqueView extends StatefulWidget {
  final String perfilUsuario;
  final VoidCallback? onIrParaEntradaMercadoria;

  const ConsultaEstoqueView({
    super.key,
    this.perfilUsuario = 'gerente',
    this.onIrParaEntradaMercadoria,
  });

  @override
  State<ConsultaEstoqueView> createState() => _ConsultaEstoqueViewState();
}

class _ConsultaEstoqueViewState extends State<ConsultaEstoqueView> {
  final ConsultaEstoqueController _controller = ConsultaEstoqueController();
  final ProdutoController _produtoController = ProdutoController();

  bool get _podeGerenciar {
    final perfil = widget.perfilUsuario.trim().toLowerCase();
    return perfil == 'gerente' || perfil == 'administrador';
  }

  @override
  void initState() {
    super.initState();
    _controller.carregarEstoque();
  }

  @override
  void dispose() {
    _controller.dispose();
    _produtoController.dispose();
    super.dispose();
  }

  Future<void> _abrirEdicaoProduto(ProdutoModel produto) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ProdutoFormDialog(
        produto: produto,
        categorias: _controller.categorias,
        readOnly: !_podeGerenciar,
        onSave: (model) async {
          final ok = await _produtoController.salvarProduto(model);
          if (!mounted) return false;
          if (!ok && _produtoController.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_produtoController.errorMessage!)),
            );
          }
          return ok;
        },
      ),
    );

    if (saved == true && mounted) {
      await _controller.carregarEstoque();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estoque/produto atualizado.')),
      );
    }
  }

  String _rotuloAlerta(ProdutoModel p) {
    if (!p.isAtivo) return 'INATIVO';
    if (p.saldoAtual <= 0) return 'ZERADO';
    if (p.saldoAtual <= p.estoqueMinimo) return 'ABAIXO DO MÍNIMO';
    return 'OK';
  }

  Color _corAlerta(ProdutoModel p) {
    if (!p.isAtivo) return Colors.white38;
    if (p.saldoAtual <= 0) return Colors.redAccent;
    if (p.saldoAtual <= p.estoqueMinimo) return const Color(0xFFFFE600);
    return const Color(0xFF00E5FF);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final lista = _controller.produtosExibidos;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'CONSULTA E ALERTA DE ESTOQUE (RF-05)',
                    style: TextStyle(
                      color: Color(0xFFFF2A85),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _controller.limparFiltros,
                  icon: const Icon(Icons.filter_alt_off, size: 18),
                  label: const Text('Limpar filtros'),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Atualizar estoque',
                  onPressed: _controller.carregarEstoque,
                  icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ResumoCard(
                  titulo: 'ITENS MONITORADOS',
                  valor: '${_controller.totalItens}',
                  subtitulo: 'Custo total: R\$ ${_controller.valorTotalCusto.toStringAsFixed(2)}',
                  cor: const Color(0xFF00E5FF),
                  icone: Icons.inventory_2_outlined,
                  selecionado: _controller.filtroAlerta == NivelAlertaEstoque.todos,
                  onTap: () => _controller.setFiltroAlerta(NivelAlertaEstoque.todos),
                ),
                _ResumoCard(
                  titulo: 'ALERTA MÍNIMO',
                  valor: '${_controller.totalEmAlerta}',
                  subtitulo: 'Saldo <= estoque mínimo',
                  cor: const Color(0xFFFFE600),
                  icone: Icons.warning_amber_rounded,
                  selecionado:
                      _controller.filtroAlerta == NivelAlertaEstoque.emAlerta,
                  onTap: () =>
                      _controller.setFiltroAlerta(NivelAlertaEstoque.emAlerta),
                ),
                _ResumoCard(
                  titulo: 'ESTOQUE ZERADO',
                  valor: '${_controller.totalZerados}',
                  subtitulo: 'Reposição urgente',
                  cor: Colors.redAccent,
                  icone: Icons.error_outline_rounded,
                  selecionado: _controller.filtroAlerta ==
                      NivelAlertaEstoque.criticoZerado,
                  onTap: () => _controller
                      .setFiltroAlerta(NivelAlertaEstoque.criticoZerado),
                ),
                _ResumoCard(
                  titulo: 'POTENCIAL VENDA',
                  valor: 'R\$ ${_controller.valorTotalVenda.toStringAsFixed(2)}',
                  subtitulo: 'Saldo x preço venda',
                  cor: const Color(0xFFFF2A85),
                  icone: Icons.attach_money_rounded,
                  selecionado: false,
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: _controller.setSearchQuery,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar por código, produto, categoria ou unidade...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
                filled: true,
                fillColor: const Color(0xFF140D26),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Ativos'),
                  selected: _controller.filtroSituacao == 'ativo',
                  onSelected: (_) => _controller.setFiltroSituacao('ativo'),
                ),
                ChoiceChip(
                  label: const Text('Todos (incl. inativos)'),
                  selected: _controller.filtroSituacao == 'todos',
                  onSelected: (_) => _controller.setFiltroSituacao('todos'),
                ),
                ChoiceChip(
                  label: const Text('Todas categorias'),
                  selected: _controller.filtroCategoriaId == null,
                  onSelected: (_) => _controller.setFiltroCategoria(null),
                ),
                ..._controller.categorias.map(
                  (cat) => ChoiceChip(
                    label: Text(cat.nome),
                    selected: _controller.filtroCategoriaId == cat.id,
                    onSelected: (_) => _controller.setFiltroCategoria(cat.id),
                  ),
                ),
              ],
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
                  'Nenhum item encontrado para os filtros selecionados.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              ...lista.map((p) {
                final cor = _corAlerta(p);
                final alerta = _rotuloAlerta(p);
                final deficit = (p.estoqueMinimo - p.saldoAtual) > 0
                    ? (p.estoqueMinimo - p.saldoAtual)
                    : 0.0;
                final proporcao = p.estoqueMinimo > 0
                    ? (p.saldoAtual / p.estoqueMinimo).clamp(0.0, 1.0)
                    : (p.saldoAtual > 0 ? 1.0 : 0.0);

                return Card(
                  color: const Color(0xFF140D26),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: cor.withValues(alpha: 0.55)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: cor.withValues(alpha: 0.16),
                              child: Icon(Icons.inventory_2_rounded, color: cor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${p.codigoInterno.toUpperCase()} • ${p.nome}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Categoria: ${p.categoriaNome ?? p.categoriaId} • Un: ${p.unidadeMedida} • Custo: R\$ ${p.precoCusto.toStringAsFixed(2)} • Venda: R\$ ${p.precoVenda.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: cor),
                              ),
                              child: Text(
                                alerta,
                                style: TextStyle(
                                  color: cor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Saldo atual: ${p.saldoAtual.toStringAsFixed(3)} ${p.unidadeMedida} / Mínimo: ${p.estoqueMinimo.toStringAsFixed(3)} ${p.unidadeMedida}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (p.isAtivo && deficit > 0)
                              Text(
                                'Repor pelo menos: +${deficit.toStringAsFixed(3)} ${p.unidadeMedida}',
                                style: TextStyle(
                                  color: cor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: proporcao,
                            minHeight: 7,
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation<Color>(cor),
                          ),
                        ),
                        if (_podeGerenciar) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => _abrirEdicaoProduto(p),
                                icon: const Icon(Icons.edit_outlined, size: 17),
                                label: const Text('Ajustar Mínimo / Dados'),
                              ),
                              if (widget.onIrParaEntradaMercadoria != null) ...[
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFE600),
                                    foregroundColor: const Color(0xFF0B0718),
                                  ),
                                  onPressed: widget.onIrParaEntradaMercadoria,
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 17,
                                  ),
                                  label: const Text(
                                    'Registrar Entrada',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _ResumoCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String subtitulo;
  final Color cor;
  final IconData icone;
  final bool selecionado;
  final VoidCallback? onTap;

  const _ResumoCard({
    required this.titulo,
    required this.valor,
    required this.subtitulo,
    required this.cor,
    required this.icone,
    required this.selecionado,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 215,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF140D26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado ? cor : cor.withValues(alpha: 0.4),
            width: selecionado ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: cor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                Icon(icone, color: cor, size: 18),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}