import 'package:flutter/material.dart';

import '../../model/ProdutoModel.dart';

class ProdutoFormDialog extends StatefulWidget {
  final ProdutoModel? produto;
  final List<CategoriaProdutoModel> categorias;
  final bool readOnly;
  final Future<bool> Function(ProdutoModel model)? onSave;

  const ProdutoFormDialog({
    super.key,
    this.produto,
    required this.categorias,
    this.readOnly = false,
    this.onSave,
  });

  @override
  State<ProdutoFormDialog> createState() => _ProdutoFormDialogState();
}

class _ProdutoFormDialogState extends State<ProdutoFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codigoCtrl;
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _unidadeCtrl;
  late final TextEditingController _custoCtrl;
  late final TextEditingController _vendaCtrl;
  late final TextEditingController _saldoCtrl;
  late final TextEditingController _minimoCtrl;
  late int _categoriaId;
  late String _situacao;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    _codigoCtrl = TextEditingController(text: p?.codigoInterno ?? '');
    _nomeCtrl = TextEditingController(text: p?.nome ?? '');
    _unidadeCtrl = TextEditingController(text: p?.unidadeMedida ?? 'un');
    _custoCtrl = TextEditingController(
      text: (p?.precoCusto ?? 0.0).toStringAsFixed(2),
    );
    _vendaCtrl = TextEditingController(
      text: (p?.precoVenda ?? 0.0).toStringAsFixed(2),
    );
    _saldoCtrl = TextEditingController(
      text: (p?.saldoAtual ?? 0.0).toStringAsFixed(3),
    );
    _minimoCtrl = TextEditingController(
      text: (p?.estoqueMinimo ?? 0.0).toStringAsFixed(3),
    );

    _categoriaId = p?.categoriaId ??
        (widget.categorias.isNotEmpty ? widget.categorias.first.id : 1);
    _situacao = (p?.situacao ?? 'ativo').toLowerCase();
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nomeCtrl.dispose();
    _unidadeCtrl.dispose();
    _custoCtrl.dispose();
    _vendaCtrl.dispose();
    _saldoCtrl.dispose();
    _minimoCtrl.dispose();
    super.dispose();
  }

  double _parseNum(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0.0;

  Future<void> _handleSubmit() async {
    if (widget.readOnly || widget.onSave == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final model = ProdutoModel(
      id: widget.produto?.id,
      categoriaId: _categoriaId,
      codigoInterno: _codigoCtrl.text,
      nome: _nomeCtrl.text,
      unidadeMedida: _unidadeCtrl.text,
      precoCusto: _parseNum(_custoCtrl.text),
      precoVenda: _parseNum(_vendaCtrl.text),
      saldoAtual: _parseNum(_saldoCtrl.text),
      estoqueMinimo: _parseNum(_minimoCtrl.text),
      situacao: _situacao,
    );

    final ok = await widget.onSave!(model);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.produto != null && !widget.readOnly;
    final title = widget.readOnly
        ? 'DETALHES DO PRODUTO / INSUMO'
        : (isEditing ? 'EDITAR PRODUTO / INSUMO' : 'NOVO PRODUTO / INSUMO');

    return AlertDialog(
      backgroundColor: const Color(0xFF140D26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF00E5FF)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF00E5FF),
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _codigoCtrl,
                        label: 'Código Interno *',
                        hint: 'beb-002',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o código'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        controller: _unidadeCtrl,
                        label: 'Unidade *',
                        hint: 'un, cx, pct...',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe a unidade'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _nomeCtrl,
                  label: 'Nome do Produto / Insumo *',
                  hint: 'suco natural lata',
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o nome'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: widget.categorias.any((c) => c.id == _categoriaId)
                            ? _categoriaId
                            : (widget.categorias.isNotEmpty
                                ? widget.categorias.first.id
                                : null),
                        dropdownColor: const Color(0xFF140D26),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Categoria *',
                          labelStyle: TextStyle(color: Colors.white70),
                        ),
                        items: widget.categorias
                            .map(
                              (c) => DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(c.nome),
                              ),
                            )
                            .toList(),
                        onChanged: widget.readOnly
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _categoriaId = val);
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _situacao,
                        dropdownColor: const Color(0xFF140D26),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Situação',
                          labelStyle: TextStyle(color: Colors.white70),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'ativo', child: Text('ativo')),
                          DropdownMenuItem(
                            value: 'inativo',
                            child: Text('inativo'),
                          ),
                        ],
                        onChanged: widget.readOnly
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _situacao = val);
                                }
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _custoCtrl,
                        label: 'Preço Custo (R\$) *',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => _parseNum(v ?? '') < 0
                            ? 'Valor inválido'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        controller: _vendaCtrl,
                        label: 'Preço Venda (R\$) *',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => _parseNum(v ?? '') < 0
                            ? 'Valor inválido'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _saldoCtrl,
                        label: 'Saldo Inicial / Atual *',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => _parseNum(v ?? '') < 0
                            ? 'Saldo inválido'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        controller: _minimoCtrl,
                        label: 'Estoque Mínimo *',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => _parseNum(v ?? '') < 0
                            ? 'Mínimo inválido'
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, false),
          child: Text(widget.readOnly ? 'Fechar' : 'Cancelar'),
        ),
        if (!widget.readOnly)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A85),
            ),
            onPressed: _submitting ? null : _handleSubmit,
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Salvar'),
          ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: widget.readOnly,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        labelStyle: const TextStyle(color: Colors.white70),
      ),
    );
  }
}