import 'package:flutter/material.dart';

import '../../controller/ProdutoController.dart';
import '../../model/ProdutoModel.dart';
import 'ProdutoFormDialog.dart';

class ProdutosView extends StatefulWidget {
  final String perfilUsuario;

  const ProdutosView({
    super.key,
    this.perfilUsuario = 'gerente',
  });

  @override
  State<ProdutosView> createState() => _ProdutosViewState();
}

class _ProdutosViewState extends State<ProdutosView> {
  final ProdutoController _controller = ProdutoController();

  bool get _podeGerenciar {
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

  Future<void> _abrirFormulario({
    ProdutoModel? produto,
    bool readOnly = false,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ProdutoFormDialog(
        produto: produto,
        categorias: _controller.categorias,
        readOnly: readOnly || !_podeGerenciar,
        onSave: (model) async {
          final ok = await _controller.salvarProduto(model);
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
        const SnackBar(content: Text('Produto/insumo salvo com sucesso.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final lista = _controller.produtosFiltrados;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'PRODUTOS E INSUMOS (RF-02)',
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
                if (_podeGerenciar)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2A85),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _abrirFormulario(),
                    icon: const Icon(Icons.add_box_rounded),
                    label: const Text(
                      'Novo Produto / Insumo',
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
                hintText: 'Buscar por código, nome, categoria ou unidade...',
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
                  'Nenhum produto ou insumo encontrado.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              ...lista.map((p) {
                final alertaMinimo = p.isAtivo && p.abaixoEstoqueMinimo;
                return Card(
                  color: const Color(0xFF140D26),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: !p.isAtivo
                          ? Colors.redAccent.withValues(alpha: 0.4)
                          : alertaMinimo
                          ? const Color(0xFFFFE600)
                          : const Color(0xFF00E5FF).withValues(alpha: 0.35),
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0x2600E5FF),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        color: alertaMinimo
                            ? const Color(0xFFFFE600)
                            : const Color(0xFF00E5FF),
                      ),
                    ),
                    title: Text(
                      '${p.codigoInterno.toUpperCase()} • ${p.nome}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Categoria: ${p.categoriaNome ?? p.categoriaId} • Un: ${p.unidadeMedida} • Situação: ${p.situacao}\nCusto: R\$ ${p.precoCusto.toStringAsFixed(2)} • Venda: R\$ ${p.precoVenda.toStringAsFixed(2)} • Saldo: ${p.saldoAtual.toStringAsFixed(3)} (Mín: ${p.estoqueMinimo.toStringAsFixed(3)})',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        IconButton(
                          tooltip: 'Visualizar',
                          onPressed: () =>
                              _abrirFormulario(produto: p, readOnly: true),
                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: Color(0xFF00E5FF),
                          ),
                        ),
                        if (_podeGerenciar) ...[
                          IconButton(
                            tooltip: 'Editar',
                            onPressed: () => _abrirFormulario(produto: p),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFFE600),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _controller.alternarSituacao(p),
                            child: Text(p.isAtivo ? 'Inativar' : 'Ativar'),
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