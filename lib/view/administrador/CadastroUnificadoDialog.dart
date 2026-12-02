import 'package:flutter/material.dart';

import '../../model/ColaboradorModel.dart';
import '../../model/FornecedorModel.dart';

enum TipoCadastroEntidade { funcionario, fornecedor }

class CadastroUnificadoDialog extends StatefulWidget {
  final TipoCadastroEntidade tipoInicial;
  final ColaboradorModel? colaborador;
  final FornecedorModel? fornecedor;
  final List<Map<String, dynamic>> perfisAcesso;
  final bool readOnly;
  final Future<bool> Function(ColaboradorModel model)? onSaveColaborador;
  final Future<bool> Function(FornecedorModel model)? onSaveFornecedor;

  const CadastroUnificadoDialog({
    super.key,
    this.tipoInicial = TipoCadastroEntidade.funcionario,
    this.colaborador,
    this.fornecedor,
    this.perfisAcesso = const [],
    this.readOnly = false,
    this.onSaveColaborador,
    this.onSaveFornecedor,
  });

  @override
  State<CadastroUnificadoDialog> createState() =>
      _CadastroUnificadoDialogState();
}

class _CadastroUnificadoDialogState extends State<CadastroUnificadoDialog> {
  final _formKey = GlobalKey<FormState>();
  late TipoCadastroEntidade _tipoSelecionado;
  bool _submitting = false;

  // Controllers Funcionário
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _cpfCtrl;
  late final TextEditingController _loginCtrl;
  late final TextEditingController _senhaCtrl;
  late final TextEditingController _cargoCtrl;
  late final TextEditingController _telFuncCtrl;
  late final TextEditingController _emailFuncCtrl;
  late final TextEditingController _salarioCtrl;
  late int _perfilId;
  late DateTime _dataAdmissao;
  late String _statusFunc;

  // Controllers Fornecedor
  late final TextEditingController _razaoCtrl;
  late final TextEditingController _docFiscalCtrl;
  late final TextEditingController _contatoCtrl;
  late final TextEditingController _telFornCtrl;
  late final TextEditingController _emailFornCtrl;
  late final TextEditingController _categoriaCtrl;
  late String _situacaoForn;

  bool get _isEditingOrViewing =>
      widget.colaborador != null || widget.fornecedor != null;

  @override
  void initState() {
    super.initState();
    if (widget.colaborador != null) {
      _tipoSelecionado = TipoCadastroEntidade.funcionario;
    } else if (widget.fornecedor != null) {
      _tipoSelecionado = TipoCadastroEntidade.fornecedor;
    } else {
      _tipoSelecionado = widget.tipoInicial;
    }

    // Inicializa campos de Funcionário
    final c = widget.colaborador;
    _nomeCtrl = TextEditingController(text: c?.nomeCompleto ?? '');
    _cpfCtrl = TextEditingController(text: c?.cpf ?? '');
    _loginCtrl = TextEditingController(text: c?.login ?? '');
    _senhaCtrl = TextEditingController();
    _cargoCtrl = TextEditingController(text: c?.cargo ?? '');
    _telFuncCtrl = TextEditingController(text: c?.telefone ?? '');
    _emailFuncCtrl = TextEditingController(text: c?.email ?? '');
    _salarioCtrl = TextEditingController(
      text: c != null ? c.salarioBase.toStringAsFixed(2) : '',
    );
    _perfilId = c?.perfilId ??
        (widget.perfisAcesso.isNotEmpty
            ? (widget.perfisAcesso.first['id'] as int)
            : 4);
    _dataAdmissao = c?.dataAdmissao ?? DateTime.now();
    _statusFunc = (c?.status ?? 'ativo').toLowerCase();

    // Inicializa campos de Fornecedor
    final f = widget.fornecedor;
    _razaoCtrl = TextEditingController(text: f?.razaoSocial ?? '');
    _docFiscalCtrl = TextEditingController(text: f?.documentoFiscal ?? '');
    _contatoCtrl = TextEditingController(text: f?.contato ?? '');
    _telFornCtrl = TextEditingController(text: f?.telefone ?? '');
    _emailFornCtrl = TextEditingController(text: f?.email ?? '');
    _categoriaCtrl =
        TextEditingController(text: f?.categoriaFornecimento ?? '');
    _situacaoForn = (f?.situacao ?? 'ativo').toLowerCase();
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _cpfCtrl.dispose();
    _loginCtrl.dispose();
    _senhaCtrl.dispose();
    _cargoCtrl.dispose();
    _telFuncCtrl.dispose();
    _emailFuncCtrl.dispose();
    _salarioCtrl.dispose();
    _razaoCtrl.dispose();
    _docFiscalCtrl.dispose();
    _contatoCtrl.dispose();
    _telFornCtrl.dispose();
    _emailFornCtrl.dispose();
    _categoriaCtrl.dispose();
    super.dispose();
  }

  Future<void> _selecionarDataAdmissao() async {
    if (widget.readOnly) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataAdmissao,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dataAdmissao = picked);
    }
  }

  String _formatDateBr(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  Future<void> _handleSubmit() async {
    if (widget.readOnly) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    bool ok = false;

    if (_tipoSelecionado == TipoCadastroEntidade.funcionario &&
        widget.onSaveColaborador != null) {
      final salario =
          double.tryParse(_salarioCtrl.text.trim().replaceAll(',', '.')) ?? 0.0;

      final model = ColaboradorModel(
        id: widget.colaborador?.id,
        perfilId: _perfilId,
        nomeCompleto: _nomeCtrl.text,
        cpf: _cpfCtrl.text,
        login: _loginCtrl.text,
        senhaHash: _senhaCtrl.text,
        cargo: _cargoCtrl.text,
        telefone: _telFuncCtrl.text,
        email: _emailFuncCtrl.text,
        dataAdmissao: _dataAdmissao,
        salarioBase: salario,
        status: _statusFunc,
      );
      ok = await widget.onSaveColaborador!(model);
    } else if (_tipoSelecionado == TipoCadastroEntidade.fornecedor &&
        widget.onSaveFornecedor != null) {
      final model = FornecedorModel(
        id: widget.fornecedor?.id,
        razaoSocial: _razaoCtrl.text,
        documentoFiscal: _docFiscalCtrl.text,
        contato: _contatoCtrl.text,
        telefone: _telFornCtrl.text,
        email: _emailFornCtrl.text,
        categoriaFornecimento: _categoriaCtrl.text,
        situacao: _situacaoForn,
      );
      ok = await widget.onSaveFornecedor!(model);
    }

    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isFuncionario = _tipoSelecionado == TipoCadastroEntidade.funcionario;
    final accent =
        isFuncionario ? const Color(0xFF00E5FF) : const Color(0xFFFFE600);

    final labelEntidade = isFuncionario ? 'FUNCIONÁRIO' : 'FORNECEDOR';
    final title = widget.readOnly
        ? 'DETALHES DO $labelEntidade'
        : (_isEditingOrViewing
            ? 'EDITAR $labelEntidade'
            : 'NOVO CADASTRO • $labelEntidade');

    return AlertDialog(
      backgroundColor: const Color(0xFF140D26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: accent,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_isEditingOrViewing) ...[
                  SegmentedButton<TipoCadastroEntidade>(
                    segments: const [
                      ButtonSegment(
                        value: TipoCadastroEntidade.funcionario,
                        icon: Icon(Icons.badge_rounded),
                        label: Text('Funcionário'),
                      ),
                      ButtonSegment(
                        value: TipoCadastroEntidade.fornecedor,
                        icon: Icon(Icons.local_shipping_rounded),
                        label: Text('Fornecedor'),
                      ),
                    ],
                    selected: {_tipoSelecionado},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _tipoSelecionado = selection.first;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                if (isFuncionario)
                  ..._buildCamposFuncionario()
                else
                  ..._buildCamposFornecedor(),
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

  List<Widget> _buildCamposFuncionario() {
    final isNew = widget.colaborador == null;
    final perfisDisponiveis = widget.perfisAcesso.isNotEmpty
        ? widget.perfisAcesso
        : const [
            {'id': 1, 'nome': 'administrador'},
            {'id': 2, 'nome': 'tecnico'},
            {'id': 3, 'nome': 'gerente'},
            {'id': 4, 'nome': 'caixa'},
          ];

    return [
      _buildField(
        controller: _nomeCtrl,
        label: 'Nome Completo *',
        hint: 'joao da silva',
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Informe o nome completo' : null,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildField(
              controller: _cpfCtrl,
              label: 'CPF (11 dígitos) *',
              hint: '12345678901',
              keyboardType: TextInputType.number,
              validator: (v) {
                final clean = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                if (clean.length != 11) return 'CPF deve ter 11 dígitos';
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildField(
              controller: _cargoCtrl,
              label: 'Cargo *',
              hint: 'operador de caixa',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o cargo' : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              value: perfisDisponiveis.any((p) => p['id'] == _perfilId)
                  ? _perfilId
                  : (perfisDisponiveis.first['id'] as int),
              dropdownColor: const Color(0xFF140D26),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Perfil de Acesso *',
                labelStyle: TextStyle(color: Colors.white70),
              ),
              items: perfisDisponiveis
                  .map(
                    (p) => DropdownMenuItem<int>(
                      value: p['id'] as int,
                      child: Text((p['nome'] ?? '').toString()),
                    ),
                  )
                  .toList(),
              onChanged: widget.readOnly
                  ? null
                  : (val) {
                      if (val != null) setState(() => _perfilId = val);
                    },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _statusFunc,
              dropdownColor: const Color(0xFF140D26),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Status *',
                labelStyle: TextStyle(color: Colors.white70),
              ),
              items: const [
                DropdownMenuItem(value: 'ativo', child: Text('ativo')),
                DropdownMenuItem(value: 'ferias', child: Text('ferias')),
                DropdownMenuItem(
                  value: 'desativado',
                  child: Text('desativado'),
                ),
              ],
              onChanged: widget.readOnly
                  ? null
                  : (val) {
                      if (val != null) setState(() => _statusFunc = val);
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
              controller: _loginCtrl,
              label: 'Login *',
              hint: 'joao.caixa',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o login' : null,
            ),
          ),
          const SizedBox(width: 12),
          if (!widget.readOnly)
            Expanded(
              child: _buildField(
                controller: _senhaCtrl,
                label: isNew ? 'Senha *' : 'Nova Senha (opcional)',
                hint: isNew ? '••••••••' : 'Manter atual',
                obscureText: true,
                validator: (v) {
                  if (isNew && (v == null || v.trim().isEmpty)) {
                    return 'Informe uma senha';
                  }
                  return null;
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
              controller: _emailFuncCtrl,
              label: 'E-mail *',
              hint: 'joao@fliperama.com',
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'E-mail inválido' : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildField(
              controller: _telFuncCtrl,
              label: 'Telefone',
              hint: '55999112233',
              keyboardType: TextInputType.phone,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildField(
              controller: _salarioCtrl,
              label: 'Salário Base (R\$) *',
              hint: '2000.00',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final parsed =
                    double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                if (parsed == null || parsed < 0) return 'Valor inválido';
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: _selecionarDataAdmissao,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Data de Admissão *',
                  labelStyle: TextStyle(color: Colors.white70),
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                  _formatDateBr(_dataAdmissao),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildCamposFornecedor() {
    return [
      _buildField(
        controller: _razaoCtrl,
        label: 'Razão Social *',
        hint: 'distribuidora alfa ltda',
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Informe a razão social' : null,
      ),
      const SizedBox(height: 12),
      _buildField(
        controller: _docFiscalCtrl,
        label: 'CNPJ / CPF *',
        hint: '12345678000199',
        validator: (v) {
          final clean = (v ?? '').replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
          if (clean.length < 11) return 'Informe um CNPJ ou CPF válido';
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
              controller: _telFornCtrl,
              label: 'Telefone',
              hint: '55999887766',
              keyboardType: TextInputType.phone,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildField(
              controller: _emailFornCtrl,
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
        value: _situacaoForn,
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
                if (val != null) setState(() => _situacaoForn = val);
              },
      ),
    ];
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: widget.readOnly,
      obscureText: obscureText,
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