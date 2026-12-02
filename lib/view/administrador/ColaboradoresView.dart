import 'package:flutter/material.dart';

import '../../controller/FornecedorController.dart';
import '../../model/FornecedorModel.dart';
import 'FornecedorFormDialog.dart';

enum CategoriaPessoa {
  todos('Todos'),
  funcionario('Funcionários'),
  fornecedor('Fornecedores');

  final String label;
  const CategoriaPessoa(this.label);
}

class ColaboradoresView extends StatefulWidget {
  const ColaboradoresView({super.key});

  @override
  State<ColaboradoresView> createState() => _ColaboradoresViewState();
}

class _ColaboradoresViewState extends State<ColaboradoresView> {
  final FornecedorController _fornecedorController = FornecedorController();

  CategoriaPessoa _selectedCategory = CategoriaPessoa.todos;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _funcionarios = [
    {
      'nome': 'weslley adm',
      'subtitulo': 'login: weslley.adm • cargo: administrador',
      'contato': 'weslleyadm@gmail.com • 5555933334444',
      'detalhe': 'Perfil: administrador • Admissão: 02/12/2026',
      'status': 'ativo',
    },
    {
      'nome': 'weslley caixa',
      'subtitulo': 'login: weslley.caixa • cargo: operador de caixa',
      'contato': 'weslley@gmail.com • 5555911112222',
      'detalhe': 'Perfil: caixa • Admissão: 02/12/2026',
      'status': 'ativo',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fornecedorController.carregarFornecedores();
  }

  @override
  void dispose() {
    _fornecedorController.dispose();
    super.dispose();
  }

  Future<void> _abrirFormularioFornecedor({
    FornecedorModel? fornecedor,
    bool readOnly = false,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => FornecedorFormDialog(
        fornecedor: fornecedor,
        readOnly: readOnly,
        onSave: (model) async {
          final ok = await _fornecedorController.salvarFornecedor(model);
          if (!mounted) return false;
          if (!ok && _fornecedorController.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_fornecedorController.errorMessage!)),
            );
          }
          return ok;
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            fornecedor == null
                ? 'Fornecedor cadastrado com sucesso.'
                : 'Fornecedor atualizado com sucesso.',
          ),
        ),
      );
    }
  }

  Future<void> _alternarSituacaoFornecedor(FornecedorModel fornecedor) async {
    final ok = await _fornecedorController.alternarSituacao(fornecedor);
    if (!mounted) return;
    if (!ok && _fornecedorController.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_fornecedorController.errorMessage!)),
      );
    }
  }

  List<Map<String, dynamic>> get _funcionariosFiltrados {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _funcionarios;
    return _funcionarios.where((f) {
      final texto = '${f['nome']} ${f['subtitulo']} ${f['contato']} ${f['detalhe']}'
          .toLowerCase();
      return texto.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fornecedorController,
      builder: (context, _) {
        final showFuncionarios =
            _selectedCategory == CategoriaPessoa.todos ||
            _selectedCategory == CategoriaPessoa.funcionario;
        final showFornecedores =
            _selectedCategory == CategoriaPessoa.todos ||
            _selectedCategory == CategoriaPessoa.fornecedor;

        final fornecedores = _fornecedorController.fornecedoresFiltrados;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'COLABORADORES E FORNECEDORES (RF-01)',
                    style: TextStyle(
                      color: Color(0xFFFF2A85),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFE600),
                    foregroundColor: const Color(0xFF0B0718),
                  ),
                  onPressed: () => _abrirFormularioFornecedor(),
                  icon: const Icon(Icons.add_business_rounded),
                  label: const Text(
                    'Novo Fornecedor',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _fornecedorController.setSearchQuery(value);
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText:
                    'Buscar por nome, razão social, CNPJ/CPF, contato ou e-mail...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
                filled: true,
                fillColor: const Color(0xFF140D26),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.35),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00E5FF)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CategoriaPessoa.values.map((category) {
                final isSelected = _selectedCategory == category;
                final accent = category == CategoriaPessoa.funcionario
                    ? const Color(0xFF00E5FF)
                    : category == CategoriaPessoa.fornecedor
                    ? const Color(0xFFFFE600)
                    : Colors.white;

                return ChoiceChip(
                  label: Text(
                    category.label,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF0B0718)
                          : Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor:
                      accent == Colors.white ? const Color(0xFF00E5FF) : accent,
                  backgroundColor: const Color(0xFF140D26),
                  side: BorderSide(
                    color: isSelected ? Colors.transparent : Colors.white24,
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                );
              }).toList(),
            ),
            if (showFornecedores) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Situação fornecedores: ',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(width: 8),
                  for (final s in const ['todos', 'ativo', 'inativo']) ...[
                    ChoiceChip(
                      label: Text(s),
                      selected: _fornecedorController.filtroSituacao == s,
                      onSelected: (_) =>
                          _fornecedorController.setFiltroSituacao(s),
                    ),
                    const SizedBox(width: 6),
                  ],
                  const Spacer(),
                  IconButton(
                    tooltip: 'Atualizar lista',
                    onPressed: _fornecedorController.carregarFornecedores,
                    icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (showFuncionarios) ...[
              const Text(
                'FUNCIONÁRIOS',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              ..._funcionariosFiltrados.map((item) {
                return Card(
                  color: const Color(0xFF140D26),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x2600E5FF),
                      child: Icon(Icons.badge_rounded, color: Color(0xFF00E5FF)),
                    ),
                    title: Text(
                      item['nome'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${item['subtitulo']}\n${item['contato']} • ${item['detalhe']} • Status: ${item['status']}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    isThreeLine: true,
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],
            if (showFornecedores) ...[
              const Text(
                'FORNECEDORES',
                style: TextStyle(
                  color: Color(0xFFFFE600),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              if (_fornecedorController.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_fornecedorController.errorMessage != null)
                Text(
                  _fornecedorController.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                )
              else if (fornecedores.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Nenhum fornecedor encontrado.',
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              else
                ...fornecedores.map((f) {
                  final ativo = f.isAtivo;
                  final accent =
                      ativo ? const Color(0xFFFFE600) : Colors.redAccent;

                  return Card(
                    color: const Color(0xFF140D26),
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: accent.withValues(alpha: 0.4)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: accent.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.local_shipping_rounded,
                          color: accent,
                        ),
                      ),
                      title: Text(
                        f.razaoSocial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Doc: ${f.documentoFiscal} • Categoria: ${f.categoriaFornecimento ?? '-'}\nContato: ${f.contato ?? '-'} • Tel: ${f.telefone ?? '-'} • E-mail: ${f.email ?? '-'} • Situação: ${f.situacao}',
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
                            onPressed: () => _abrirFormularioFornecedor(
                              fornecedor: f,
                              readOnly: true,
                            ),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              color: Color(0xFF00E5FF),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Editar',
                            onPressed: () =>
                                _abrirFormularioFornecedor(fornecedor: f),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFFE600),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _alternarSituacaoFornecedor(f),
                            child: Text(ativo ? 'Inativar' : 'Ativar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ],
        );
      },
    );
  }
}