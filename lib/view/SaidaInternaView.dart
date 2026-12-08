import 'package:flutter/material.dart';

import '../controller/SaidaInternaController.dart';
import '../model/ColaboradorModel.dart';
import '../model/ProdutoModel.dart';
import '../service/SaidaInternaService.dart';

class SaidaInternaView extends StatefulWidget {
  final ColaboradorModel? colaborador;

  const SaidaInternaView({
    super.key,
    required this.colaborador,
  });

  @override
  State<SaidaInternaView> createState() => _SaidaInternaViewState();
}

class _SaidaInternaViewState extends State<SaidaInternaView> {
  final _controller = SaidaInternaController();
  final _quantidadeCtrl = TextEditingController(text: '1');
  final _referenciaCtrl = TextEditingController();

  int? _produtoSelecionadoId;
  String _motivoSelecionado = SaidaInternaService.motivosPermitidos.first;

  @override
  void initState() {
    super.initState();
    _controller.carregarDados();
  }

  @override
  void dispose() {
    _controller.dispose();
    _quantidadeCtrl.dispose();
    _referenciaCtrl.dispose();
    super.dispose();
  }

  String _rotuloMotivo(String motivo) {
    switch (motivo) {
      case 'manutencao de maquina':
        return 'Manutenção de Máquina / Gabinete';
      case 'uso interno':
        return 'Uso Interno / Operação';
      case 'perda / avaria':
        return 'Perda / Avaria / Descarte';
      case 'brinde / cortesia':
        return 'Brinde / Cortesia / Teste';
      default:
        return motivo;
    }
  }

  Future<void> _confirmarBaixa() async {
    final qtd =
        double.tryParse(_quantidadeCtrl.text.trim().replaceAll(',', '.')) ?? 0;

    final ok = await _controller.registrarSaida(
      colaborador: widget.colaborador,
      produtoId: _produtoSelecionadoId,
      motivo: _motivoSelecionado,
      quantidade: qtd,
      documentoReferencia: _referenciaCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      setState(() {
        _produtoSelecionadoId = null;
        _quantidadeCtrl.text = '1';
        _referenciaCtrl.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF00E5FF),
          content: Text(
            'Saída interna registrada e estoque atualizado!',
            style: TextStyle(
              color: Color(0xFF0B0718),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(_controller.errorMessage!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final produtos = _controller.produtos;
        final historico = _controller.historico;
        final isWide = MediaQuery.of(context).size.width >= 900;

        ProdutoModel? produtoAtual;
        for (final p in produtos) {
          if (p.id == _produtoSelecionadoId) {
            produtoAtual = p;
            break;
          }
        }

        final formularioCard = Card(
          color: const Color(0xFF140D26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.45),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'REGISTRAR SAÍDA INTERNA / MANUTENÇÃO',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: produtoAtual?.id,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF140D26),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Peça, Ficha ou Insumo',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(
                      Icons.build_circle_outlined,
                      color: Color(0xFFFFE600),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: produtos.map((p) {
                    return DropdownMenuItem<int>(
                      value: p.id,
                      child: Text(
                        '${p.codigoInterno.toUpperCase()} - ${p.nome} (Saldo: ${p.saldoAtual.toStringAsFixed(0)} ${p.unidadeMedida})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _produtoSelecionadoId = val),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _motivoSelecionado,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF140D26),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Finalidade / Motivo',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(
                      Icons.category_outlined,
                      color: Color(0xFF00E5FF),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: SaidaInternaService.motivosPermitidos.map((m) {
                    return DropdownMenuItem<String>(
                      value: m,
                      child: Text(_rotuloMotivo(m)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _motivoSelecionado = val);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _quantidadeCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Quantidade',
                          labelStyle: const TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _referenciaCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Máquina / OS / Observação',
                          hintText: 'ex.: Maq. Street Fighter 02 / OS-14',
                          hintStyle: const TextStyle(color: Colors.white38),
                          labelStyle: const TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (produtoAtual != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Saldo disponível atual: ${produtoAtual.saldoAtual.toStringAsFixed(0)} ${produtoAtual.unidadeMedida}',
                    style: const TextStyle(
                      color: Color(0xFFFFE600),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _controller.isSaving ? null : _confirmarBaixa,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2A85),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _controller.isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.output_rounded),
                  label: const Text(
                    'CONFIRMAR SAÍDA DE ESTOQUE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        final historicoCard = Card(
          color: const Color(0xFF140D26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFFF2A85).withValues(alpha: 0.45),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'HISTÓRICO DE SAÍDAS INTERNAS',
                      style: TextStyle(
                        color: Color(0xFFFFE600),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Atualizar',
                      onPressed: _controller.carregarDados,
                      icon: const Icon(
                        Icons.refresh,
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12),
                if (historico.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Nenhuma saída interna ou de manutenção registrada ainda.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: historico.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Colors.white10, height: 8),
                    itemBuilder: (context, index) {
                      final mov = historico[index];
                      final prod = mov['produtos'] as Map<String, dynamic>?;
                      final colab =
                          mov['colaboradores'] as Map<String, dynamic>?;
                      final nomeProd = (prod?['nome'] ?? 'Item').toString();
                      final unid = (prod?['unidade_medida'] ?? 'un').toString();
                      final qtd =
                          (mov['quantidade'] as num?)?.toDouble() ?? 0.0;
                      final motivo = (mov['motivo'] ?? '').toString();
                      final ref =
                          (mov['documento_referencia'] ?? '').toString();
                      final resp =
                          (colab?['nome_completo'] ?? 'Colaborador').toString();

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.handyman_outlined,
                          color: Color(0xFFFF2A85),
                        ),
                        title: Text(
                          '${qtd.toStringAsFixed(0)} $unid • $nomeProd',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${_rotuloMotivo(motivo)} • Por: $resp${ref.isNotEmpty ? ' • Ref: $ref' : ''}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: formularioCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 3, child: historicoCard),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    formularioCard,
                    const SizedBox(height: 16),
                    historicoCard,
                  ],
                ),
        );
      },
    );
  }
}