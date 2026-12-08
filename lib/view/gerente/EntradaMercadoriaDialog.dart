import 'package:flutter/material.dart';

import '../../model/FornecedorModel.dart';
import '../../model/MovimentacaoEstoqueModel.dart';
import '../../model/ProdutoModel.dart';

class EntradaMercadoriaDialog extends StatefulWidget {
  final int colaboradorId;
  final List<ProdutoModel> produtos;
  final List<FornecedorModel> fornecedores;
  final Future<bool> Function(
    MovimentacaoEstoqueModel entrada,
    ProdutoModel produto,
    bool atualizarPrecoCusto,
  )? onSave;

  const EntradaMercadoriaDialog({
    super.key,
    required this.colaboradorId,
    required this.produtos,
    required this.fornecedores,
    this.onSave,
  });

  @override
  State<EntradaMercadoriaDialog> createState() => _EntradaMercadoriaDialogState();
}

class _EntradaMercadoriaDialogState extends State<EntradaMercadoriaDialog> {
  final _formKey = GlobalKey<FormState>();

  late int _produtoId;
  int? _fornecedorId;
  late final TextEditingController _quantidadeCtrl;
  late final TextEditingController _custoCtrl;
  late final TextEditingController _motivoCtrl;
  late final TextEditingController _documentoCtrl;
  bool _atualizarPrecoCusto = true;
  bool _submitting = false;

  ProdutoModel? get _produtoAtual {
    for (final p in widget.produtos) {
      if (p.id == _produtoId) return p;
    }
    return widget.produtos.isNotEmpty ? widget.produtos.first : null;
  }

  @override
  void initState() {
    super.initState();
    final primeiroProduto =
        widget.produtos.isNotEmpty ? widget.produtos.first : null;
    _produtoId = primeiroProduto?.id ?? 0;
    _fornecedorId =
        widget.fornecedores.isNotEmpty ? widget.fornecedores.first.id : null;

    _quantidadeCtrl = TextEditingController(text: '1.000');
    _custoCtrl = TextEditingController(
      text: (primeiroProduto?.precoCusto ?? 0.0).toStringAsFixed(2),
    );
    _motivoCtrl = TextEditingController(text: 'compra de mercadoria');
    _documentoCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _quantidadeCtrl.dispose();
    _custoCtrl.dispose();
    _motivoCtrl.dispose();
    _documentoCtrl.dispose();
    super.dispose();
  }

  double _parseNum(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.')) ?? 0.0;

  Future<void> _handleSubmit() async {
    if (widget.onSave == null) return;
    if (!_formKey.currentState!.validate()) return;

    final produto = _produtoAtual;
    if (produto == null || produto.id == null) return;

    final qtd = _parseNum(_quantidadeCtrl.text);
    if (qtd <= 0) return;

    setState(() => _submitting = true);

    final entrada = MovimentacaoEstoqueModel(
      produtoId: produto.id!,
      colaboradorId: widget.colaboradorId,
      fornecedorId: _fornecedorId,
      tipoMovimentacao: 'entrada',
      motivo: _motivoCtrl.text,
      quantidade: qtd,
      custoUnitario: _parseNum(_custoCtrl.text),
      documentoReferencia: _documentoCtrl.text,
    );

    final ok = await widget.onSave!(entrada, produto, _atualizarPrecoCusto);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final prod = _produtoAtual;

    return AlertDialog(
      backgroundColor: const Color(0xFF140D26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF00E5FF)),
      ),
      title: const Text(
        'REGISTRAR ENTRADA DE MERCADORIA (RF-03)',
        style: TextStyle(
          color: Color(0xFF00E5FF),
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: widget.produtos.any((p) => p.id == _produtoId)
                      ? _produtoId
                      : null,
                  dropdownColor: const Color(0xFF140D26),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Produto / Insumo *',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  items: widget.produtos
                      .map(
                        (p) => DropdownMenuItem<int>(
                          value: p.id,
                          child: Text(
                            '${p.codigoInterno.toUpperCase()} - ${p.nome} (Saldo: ${p.saldoAtual.toStringAsFixed(0)} ${p.unidadeMedida})',
                          ),
                        ),
                      )
                      .toList(),
                  validator: (v) => v == null ? 'Selecione um produto' : null,
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _produtoId = val;
                      final escolhido = widget.produtos.firstWhere(
                        (p) => p.id == val,
                      );
                      _custoCtrl.text = escolhido.precoCusto.toStringAsFixed(2);
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  value: _fornecedorId,
                  dropdownColor: const Color(0xFF140D26),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Fornecedor',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Sem fornecedor vinculado'),
                    ),
                    ...widget.fornecedores.map(
                      (f) => DropdownMenuItem<int?>(
                        value: f.id,
                        child: Text(f.razaoSocial),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _fornecedorId = val),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantidadeCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText:
                              'Quantidade (${prod?.unidadeMedida ?? 'un'}) *',
                          labelStyle: const TextStyle(color: Colors.white70),
                        ),
                        validator: (v) {
                          final n = _parseNum(v ?? '');
                          if (n <= 0) return 'Informe quantidade > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _custoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Custo Unitário (R\$) *',
                          labelStyle: const TextStyle(color: Colors.white70),
                        ),
                        validator: (v) => _parseNum(v ?? '') < 0
                            ? 'Custo inválido'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _motivoCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Motivo *',
                    hintText: 'compra de mercadoria, reposicao de estoque...',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o motivo'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _documentoCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Documento de Referência (NF / Cupom)',
                    hintText: 'nf-1045',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _atualizarPrecoCusto,
                  activeColor: const Color(0xFF00E5FF),
                  title: const Text(
                    'Atualizar preço de custo do produto com este valor',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  onChanged: (v) =>
                      setState(() => _atualizarPrecoCusto = v ?? true),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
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
              : const Text('Registrar Entrada'),
        ),
      ],
    );
  }
}