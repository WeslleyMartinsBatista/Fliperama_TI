import 'package:flutter/material.dart';

import '../../controller/MaquinaArcadeController.dart';
import '../../model/MaquinaArcadeModel.dart';
import 'MaquinaArcadeFormDialog.dart';

class MaquinasArcadeView extends StatefulWidget {
  final String perfilUsuario;

  const MaquinasArcadeView({
    super.key,
    this.perfilUsuario = 'gerente',
  });

  @override
  State<MaquinasArcadeView> createState() => _MaquinasArcadeViewState();
}

class _MaquinasArcadeViewState extends State<MaquinasArcadeView> {
  final MaquinaArcadeController _controller = MaquinaArcadeController();

  bool get _podeGerenciar {
    final perfil = widget.perfilUsuario.trim().toLowerCase();
    return perfil == 'gerente' || perfil == 'administrador';
  }

  @override
  void initState() {
    super.initState();
    _controller.carregarMaquinas();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario({
    MaquinaArcadeModel? maquina,
    bool readOnly = false,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => MaquinaArcadeFormDialog(
        maquina: maquina,
        readOnly: readOnly || !_podeGerenciar,
        onSave: (model) async {
          final ok = await _controller.salvarMaquina(model);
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
        const SnackBar(content: Text('Máquina de arcade salva com sucesso.')),
      );
    }
  }

  Color _corStatus(String status) {
    switch (status.toLowerCase()) {
      case 'operando':
        return const Color(0xFF00E5FF);
      case 'manutencao':
        return const Color(0xFFFFE600);
      default:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final lista = _controller.maquinasFiltradas;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'MÁQUINAS DE ARCADE (RF-04)',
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
                  onPressed: _controller.carregarMaquinas,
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
                    icon: const Icon(Icons.videogame_asset_rounded),
                    label: const Text(
                      'Nova Máquina',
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
                hintText: 'Buscar por patrimônio, jogo ou status...',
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
                  label: const Text('Todos'),
                  selected: _controller.filtroStatus == 'todos',
                  onSelected: (_) => _controller.setFiltroStatus('todos'),
                ),
                ChoiceChip(
                  label: const Text('operando'),
                  selected: _controller.filtroStatus == 'operando',
                  onSelected: (_) => _controller.setFiltroStatus('operando'),
                ),
                ChoiceChip(
                  label: const Text('manutencao'),
                  selected: _controller.filtroStatus == 'manutencao',
                  onSelected: (_) => _controller.setFiltroStatus('manutencao'),
                ),
                ChoiceChip(
                  label: const Text('inativa'),
                  selected: _controller.filtroStatus == 'inativa',
                  onSelected: (_) => _controller.setFiltroStatus('inativa'),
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
                  'Nenhuma máquina de arcade encontrada.',
                  style: TextStyle(color: Colors.white60),
                ),
              )
            else
              ...lista.map((m) {
                final cor = _corStatus(m.statusOperacional);
                return Card(
                  color: const Color(0xFF140D26),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: cor.withValues(alpha: 0.45)),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cor.withValues(alpha: 0.16),
                      child: Icon(Icons.videogame_asset_rounded, color: cor),
                    ),
                    title: Text(
                      '${m.numeroPatrimonio.toUpperCase()} • ${m.nomeJogo}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Status: ${m.statusOperacional} • Aquisição: ${m.dataAquisicaoFormatada}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        IconButton(
                          tooltip: 'Visualizar',
                          onPressed: () =>
                              _abrirFormulario(maquina: m, readOnly: true),
                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: Color(0xFF00E5FF),
                          ),
                        ),
                        if (_podeGerenciar) ...[
                          IconButton(
                            tooltip: 'Editar',
                            onPressed: () => _abrirFormulario(maquina: m),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFFE600),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _controller.alternarOperacao(m),
                            child: Text(
                              m.isOperando ? 'Manutenção' : 'Operar',
                            ),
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