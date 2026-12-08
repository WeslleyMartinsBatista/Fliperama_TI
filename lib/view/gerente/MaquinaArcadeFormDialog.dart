import 'package:flutter/material.dart';

import '../../model/MaquinaArcadeModel.dart';

class MaquinaArcadeFormDialog extends StatefulWidget {
  final MaquinaArcadeModel? maquina;
  final bool readOnly;
  final Future<bool> Function(MaquinaArcadeModel model)? onSave;

  const MaquinaArcadeFormDialog({
    super.key,
    this.maquina,
    this.readOnly = false,
    this.onSave,
  });

  @override
  State<MaquinaArcadeFormDialog> createState() => _MaquinaArcadeFormDialogState();
}

class _MaquinaArcadeFormDialogState extends State<MaquinaArcadeFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _patrimonioCtrl;
  late final TextEditingController _nomeJogoCtrl;
  late DateTime _dataAquisicao;
  late String _statusOperacional;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final m = widget.maquina;
    _patrimonioCtrl = TextEditingController(text: m?.numeroPatrimonio ?? '');
    _nomeJogoCtrl = TextEditingController(text: m?.nomeJogo ?? '');
    _dataAquisicao = m?.dataAquisicao ?? DateTime.now();
    _statusOperacional = (m?.statusOperacional ?? 'operando').toLowerCase();
  }

  @override
  void dispose() {
    _patrimonioCtrl.dispose();
    _nomeJogoCtrl.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    if (widget.readOnly) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataAquisicao,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _dataAquisicao = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (widget.readOnly || widget.onSave == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final model = MaquinaArcadeModel(
      id: widget.maquina?.id,
      numeroPatrimonio: _patrimonioCtrl.text,
      nomeJogo: _nomeJogoCtrl.text,
      dataAquisicao: _dataAquisicao,
      statusOperacional: _statusOperacional,
    );

    final ok = await widget.onSave!(model);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.maquina != null && !widget.readOnly;
    final title = widget.readOnly
        ? 'DETALHES DA MÁQUINA ARCADE'
        : (isEditing ? 'EDITAR MÁQUINA ARCADE' : 'NOVA MÁQUINA ARCADE');

    final dataLabel =
        '${_dataAquisicao.day.toString().padLeft(2, '0')}/${_dataAquisicao.month.toString().padLeft(2, '0')}/${_dataAquisicao.year}';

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
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _patrimonioCtrl,
                  readOnly: widget.readOnly,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Número de Patrimônio *',
                    hintText: 'arc-005',
                    hintStyle: TextStyle(color: Colors.white38),
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o patrimônio'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomeJogoCtrl,
                  readOnly: widget.readOnly,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nome do Jogo *',
                    hintText: 'marvel vs capcom 2',
                    hintStyle: TextStyle(color: Colors.white38),
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o nome do jogo'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selecionarData,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Data de Aquisição *',
                            labelStyle: TextStyle(color: Colors.white70),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dataLabel,
                                style: const TextStyle(color: Colors.white),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: Color(0xFF00E5FF),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _statusOperacional,
                        dropdownColor: const Color(0xFF140D26),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Status Operacional',
                          labelStyle: TextStyle(color: Colors.white70),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'operando',
                            child: Text('operando'),
                          ),
                          DropdownMenuItem(
                            value: 'manutencao',
                            child: Text('manutencao'),
                          ),
                          DropdownMenuItem(
                            value: 'inativa',
                            child: Text('inativa'),
                          ),
                        ],
                        onChanged: widget.readOnly
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _statusOperacional = val);
                                }
                              },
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
}