import 'package:flutter/material.dart';

import '../../controller/ColaboradorController.dart';
import '../../controller/FornecedorController.dart';
import '../../model/ColaboradorModel.dart';
import '../../model/FornecedorModel.dart';
import 'CadastroUnificadoDialog.dart';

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
  final ColaboradorController _colaboradorController = ColaboradorController();
  final FornecedorController _fornecedorController = FornecedorController();

  CategoriaPessoa _selectedCategory = CategoriaPessoa.todos;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _carregarTudo();
  }

  Future<void> _carregarTudo() async {
    await Future.wait([
      _colaboradorController.carregarDados(),
      _fornecedorController.carregarFornecedores(),
    ]);
  }

  @override
  void dispose() {
    _colaboradorController.dispose();
    _fornecedorController.dispose();
    super.dispose();
  }

  Future<void> _abrirFormularioUnificado({
    TipoCadastroEntidade? tipoInicial,
    ColaboradorModel? colaborador,
    FornecedorModel? fornecedor,
    bool readOnly = false,
  }) async {
    final defaultTipo = tipoInicial ??
        (fornecedor != null || _selectedCategory == CategoriaPessoa.fornecedor
            ? TipoCadastroEntidade.fornecedor
            : TipoCadastroEntidade.funcionario);

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CadastroUnificadoDialog(
        tipoInicial: defaultTipo,
        colaborador: colaborador,
        fornecedor: fornecedor,
        perfisAcesso: _colaboradorController.perfis,
        readOnly: readOnly,
        onSaveColaborador: (model) async {
          final ok = await _colaboradorController.salvarColaborador(model);
          if (!mounted) return false;
          if (!ok && _colaboradorController.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_colaboradorController.errorMessage!)),
            );
          }
          return ok;
        },
        onSaveFornecedor: (model) async {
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
        const SnackBar(content: Text('Cadastro salvo com sucesso.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _colaboradorController,
        _fornecedorController,
      ]),
      builder: (context, _) {
        final showFuncionarios =
            _selectedCategory == CategoriaPessoa.todos ||
            _selectedCategory == CategoriaPessoa.funcionario;
        final showFornecedores =
            _selectedCategory == CategoriaPessoa.todos ||
            _selectedCategory == CategoriaPessoa.fornecedor;

        final funcionarios = _colaboradorController.colaboradoresFiltrados;
        final fornecedores = _fornecedorController.fornecedoresFiltrados;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'FUNCIONÁRIOS E FORNECEDORES',
                    style: TextStyle(
                      color: Color(0xFFFF2A85),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Atualizar listas',
                  onPressed: _carregarTudo,
                  icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2A85),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _abrirFormularioUnificado(),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text(
                    'Novo Cadastro',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _colaboradorController.setSearchQuery(value);
                _fornecedorController.setSearchQuery(value);
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText:
                    'Buscar por nome, razão social, CPF/CNPJ, login, cargo ou e-mail...',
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
            const SizedBox(height: 20),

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
              if (_colaboradorController.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_colaboradorController.errorMessage != null)
                Text(
                  _colaboradorController.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                )
              else if (funcionarios.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Nenhum funcionário encontrado.',
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              else
                ...funcionarios.map((c) {
                  final ativo = c.isAtivo;
                  final accent =
                      ativo ? const Color(0xFF00E5FF) : Colors.redAccent;

                  return Card(
                    color: const Color(0xFF140D26),
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: accent.withValues(alpha: 0.35)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: accent.withValues(alpha: 0.15),
                        child: Icon(Icons.badge_rounded, color: accent),
                      ),
                      title: Text(
                        c.nomeCompleto,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Login: ${c.login} • Cargo: ${c.cargo} • Perfil: ${c.perfilNome.isNotEmpty ? c.perfilNome : c.perfilId}\nCPF: ${c.cpf ?? '-'} • E-mail: ${c.email} • Status: ${c.status}',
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
                            onPressed: () => _abrirFormularioUnificado(
                              colaborador: c,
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
                                _abrirFormularioUnificado(colaborador: c),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFFE600),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                _colaboradorController.alternarStatus(c),
                            child: Text(ativo ? 'Inativar' : 'Ativar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 18),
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
                    padding: EdgeInsets.all(20),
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
                  padding: EdgeInsets.symmetric(vertical: 12),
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
                            onPressed: () => _abrirFormularioUnificado(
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
                                _abrirFormularioUnificado(fornecedor: f),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFFFFE600),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                _fornecedorController.alternarSituacao(f),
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