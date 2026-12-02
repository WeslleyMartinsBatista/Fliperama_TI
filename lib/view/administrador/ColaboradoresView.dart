import 'package:flutter/material.dart';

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
  CategoriaPessoa _selectedCategory = CategoriaPessoa.todos;
  String _searchQuery = '';

  final List<Map<String, dynamic>>  _registros = [
    {
      'id': 1,
      'categoria': CategoriaPessoa.funcionario,
      'nome': 'weslley adm',
      'subtitulo': 'login: weslley.adm • cargo: administrador',
      'contato': 'weslleyadm@gmail.com • (55) 59333-4444',
      'detalhe': 'Perfil: administrador • Admissão: 02/12/2026',
      'status': 'ativo',
    },
    {
      'id': 2,
      'categoria': CategoriaPessoa.funcionario,
      'nome': 'weslley caixa',
      'subtitulo': 'login: weslley.caixa • cargo: operador de caixa',
      'contato': 'weslley@gmail.com • (55) 59111-2222',
      'detalhe': 'Perfil: caixa • Admissão: 02/12/2026',
      'status': 'ativo',
    },
    {
      'id': 3,
      'categoria': CategoriaPessoa.fornecedor,
      'nome': 'neo arcade peças & crt',
      'subtitulo': 'CNPJ: 12.345.678/0001-90 • Monitores & Botões',
      'contato': 'vendas@neoarcade.com.br • (11) 98888-7777',
      'detalhe': 'Prazo médio: 5 dias úteis • Pagamento: 30 dias',
      'status': 'ativo',
    },
    {
      'id': 4,
      'categoria': CategoriaPessoa.fornecedor,
      'nome': 'jamma eletrônica ltda',
      'subtitulo': 'CNPJ: 98.765.432/0001-10 • Placas & Fontes',
      'contato': 'suporte@jammaeletronica.com.br • (51) 97777-6666',
      'detalhe': 'Manutenção de gabinetes • Atendimento prioritário',
      'status': 'ativo',
    },
  ];

  List<Map<String, dynamic>>  get _filteredRegistros {
    return _registros.where((item) {
      final itemCategory = item['categoria'] as CategoriaPessoa;
      final matchesCategory =
          _selectedCategory == CategoriaPessoa.todos ||
          itemCategory == _selectedCategory;

      final query = _searchQuery.trim().toLowerCase();
      if (query.isEmpty) return matchesCategory;

      final haystack = [
        item['nome'] ?? '',
        item['subtitulo'] ?? '',
        item['contato'] ?? '',
        item['detalhe'] ?? '',
      ].join(' ').toLowerCase();

      return matchesCategory && haystack.contains(query);
    }).toList();
  }

  Color _categoryColor(CategoriaPessoa category) {
    switch (category) {
      case CategoriaPessoa.funcionario:
        return const Color(0xFF00E5FF);
      case CategoriaPessoa.fornecedor:
        return const Color(0xFFFFE600);
      case CategoriaPessoa.todos:
        return Colors.white;
    }
  }

  IconData _categoryIcon(CategoriaPessoa category) {
    switch (category) {
      case CategoriaPessoa.funcionario:
        return Icons.badge_rounded;
      case CategoriaPessoa.fornecedor:
        return Icons.local_shipping_rounded;
      case CategoriaPessoa.todos:
        return Icons.groups_rounded;
    }
  }

  void _toggleStatus(Map<String, dynamic> item) {
    final category = item['categoria'] as CategoriaPessoa;
    final currentStatus = item['status'] as String;

    setState(() {
      if (category == CategoriaPessoa.funcionario) {
        item['status'] = currentStatus == 'ativo' ? 'ferias' : 'ativo';
      } else {
        item['status'] = currentStatus == 'ativo' ? 'inativo' : 'ativo';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredRegistros;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'FUNCIONÁRIOS E FORNECEDORES',
          style: TextStyle(
            color: Color(0xFFFF2A85),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Buscar por nome, login, cargo, e-mail ou CNPJ...',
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
            final accent = _categoryColor(category);

            return ChoiceChip(
              label: Text(
                category.label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF0B0718) : Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
              selected: isSelected,
              selectedColor: accent == Colors.white
                  ? const Color(0xFF00E5FF)
                  : accent,
              backgroundColor: const Color(0xFF140D26),
              side: BorderSide(
                color: isSelected ? Colors.transparent : Colors.white24,
              ),
              onSelected: (_) => setState(() => _selectedCategory = category),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'Nenhum registro encontrado para o filtro selecionado.',
                style: TextStyle(color: Colors.white60),
              ),
            ),
          )
        else
          ...items.map((item) {
            final category = item['categoria'] as CategoriaPessoa;
            final status = item['status'] as String;
            final isInactive = status == 'inativo';
            final accent = isInactive
                ? Colors.redAccent
                : _categoryColor(category);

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
                  child: Icon(_categoryIcon(category), color: accent),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['nome'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: accent.withValues(alpha: 0.6)),
                      ),
                      child: Text(
                        category.label.toUpperCase(),
                        style: TextStyle(
                          color: accent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${item['subtitulo']}\n${item['contato']} • ${item['detalhe']} • Status: $status',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                isThreeLine: true,
                trailing: OutlinedButton(
                  onPressed: () => _toggleStatus(item),
                  child: Text(
                    category == CategoriaPessoa.funcionario
                        ? (status == 'ativo' ? 'Marcar Férias' : 'Ativar')
                        : (status == 'ativo' ? 'Desativar' : 'Ativar'),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}