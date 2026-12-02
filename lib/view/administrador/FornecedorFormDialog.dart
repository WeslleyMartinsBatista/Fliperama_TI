import 'package:flutter/material.dart';

import '../../model/FornecedorModel.dart';

class FornecedorFormDialog extends StatefulWidget {
  final FornecedorModel? fornecedor;
  final bool readOnly;
  final Future<bool> Function(FornecedorModel model)? onSave;

  const FornecedorFormDialog({
    super.key,
    this.fornecedor,
    this.readOnly = false,
    this.onSave,
  });

  @override
  State<FornecedorFormDialog> createState() => _FornecedorFormDialogState();
}

class _FornecedorFormDialogState extends State<FornecedorFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _razaoCtrl;
  late final TextEditingController _docCtrl;
  late final TextEditingController _contatoCtrl;
  late final TextEditingController _telefoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _categoriaCtrl;
  late String _situacao;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final f = widget.fornecedor;
    _razaoCtrl = TextEditingController(text: f?.razaoSocial ?? '');
    _docCtrl = TextEditingController(text: f?.documentoFiscal ?? '');
    _contatoCtrl = TextEditingController(text: f?.contato ?? '');
    _telefoneCtrl = TextEditingController(text: f?.telefone ?? '');
    _emailCtrl = TextEditingController(text: f?.email ?? '');
    _categoriaCtrl = TextEditingController(text: f?.categoriaFornecimento ?? '');
    _situacao = (f?.situacao ?? 'ativo').toLowerCase();
  }

  @override
  void dispose() {
    _razaoCtrl.dispose();
    _docCtrl.dispose();
    _contatoCtrl.dispose();
    _telefoneCtrl.dispose();
    _emailCtrl.dispose();
    _categoriaCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (widget.readOnly || widget.onSave == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final model = FornecedorModel(
      id: widget.fornecedor?.id,
      razaoSocial: _razaoCtrl.text,
      documentoFiscal: _docCtrl.text,
      contato: _contatoCtrl.text,
      telefone: _telefoneCtrl.text,
      email: _emailCtrl.text,
      categoriaFornecimento: _categoriaCtrl.text,
      situacao: _situacao,
    );

    final ok = await widget.onSave!(model);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.fornecedor != null && !widget.readOnly;
    final title = widget.readOnly
        ? 'DETALHES DO FORNECEDOR'
        : (isEditing ? 'EDITAR FORNECEDOR' : 'NOVO FORNECEDOR');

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
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildField(
                  controller: _razaoCtrl,
                  label: 'Razão Social *',
                  hint: 'distribuidora alfa ltda',
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe a razão social'
                      : null,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _docCtrl,
                  label: 'CNPJ / CPF *',
                  hint: '12345678000199',
                  validator: (v) {
                    final clean = (v ?? '')
                        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
                    if (clean.length < 11) {
                      return 'Informe um CNPJ ou CPF válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _contatoCtrl,
                  label: 'Contato Principal',
                  hint: 'joao silva',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _telefoneCtrl,
                        label: 'Telefone',
                        hint: '55999887766',
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        controller: _emailCtrl,
                        label: 'E-mail',
                        hint: 'contato@empresa.com.br',
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _categoriaCtrl,
                  label: 'Categoria de Fornecimento',
                  hint: 'pecas de manutencao, bebidas, snacks...',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _situacao,
                  dropdownColor: const Color(0xFF140D26),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Situação',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ativo', child: Text('ativo')),
                    DropdownMenuItem(value: 'inativo', child: Text('inativo')),
                  ],
                  onChanged: widget.readOnly
                      ? null
                      : (val) {
                          if (val != null) setState(() => _situacao = val);
                        },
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