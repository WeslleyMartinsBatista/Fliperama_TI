import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/ColaboradorModel.dart';

class HistoricoMovimentacaoItem {
  final String origem; // 'estoque' ou 'caixa'
  final String id;
  final String tipo;
  final String titulo;
  final String subtitulo;
  final String detalheValor;
  final DateTime? dataHora;
  final String? responsavel;

  const HistoricoMovimentacaoItem({
    required this.origem,
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.subtitulo,
    required this.detalheValor,
    this.dataHora,
    this.responsavel,
  });
}

class HistoricoMovimentacaoService {
  final SupabaseClient _client;

  HistoricoMovimentacaoService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  String normalizarPerfil(ColaboradorModel? colaborador) {
    return (colaborador?.perfilNome ?? '').trim().toLowerCase();
  }

  Future<List<HistoricoMovimentacaoItem>> buscarHistoricoPorPerfil({
    required ColaboradorModel? colaborador,
    int? caixaIdAtivo,
    int limite = 60,
  }) async {
    final perfil = normalizarPerfil(colaborador);
    final operadorId = colaborador?.id;

    if (perfil == 'caixa') {
      return _buscarHistoricoCaixa(
        operadorId: operadorId,
        caixaId: caixaIdAtivo,
        limite: limite,
      );
    }

    if (perfil == 'tecnico') {
      return _buscarHistoricoTecnico(
        colaboradorId: operadorId,
        limite: limite,
      );
    }

    if (perfil == 'gerente') {
      return _buscarHistoricoGerente(limite: limite);
    }

    // Administrador (ou fallback de auditoria completa)
    return _buscarHistoricoAdministrador(limite: limite);
  }

  Future<List<HistoricoMovimentacaoItem>> _buscarHistoricoCaixa({
    int? operadorId,
    int? caixaId,
    required int limite,
  }) async {
    var query = _client.from('movimentacoes_caixa').select('''
          id,
          caixa_id,
          colaborador_id,
          venda_id,
          tipo_lancamento,
          forma_pagamento,
          valor,
          justificativa,
          criado_em,
          colaboradores ( id, nome_completo )
        ''');

    if (caixaId != null && caixaId > 0) {
      query = query.eq('caixa_id', caixaId);
    } else if (operadorId != null && operadorId > 0) {
      query = query.eq('colaborador_id', operadorId);
    }

    final rows = await query.order('criado_em', ascending: false).limit(limite);

    return (rows as List).map((raw) {
      final map = Map<String, dynamic>.from(raw);
      final colab = map['colaboradores'] as Map<String, dynamic>?;
      final tipo = (map['tipo_lancamento'] ?? 'lancamento').toString();
      final forma = (map['forma_pagamento'] ?? '').toString();
      final valor = (map['valor'] as num?)?.toDouble() ?? 0.0;
      final just = (map['justificativa'] ?? '').toString();
      final vendaId = map['venda_id'];

      return HistoricoMovimentacaoItem(
        origem: 'caixa',
        id: 'CX-${map['id']}',
        tipo: tipo,
        titulo:
            '${tipo.replaceAll('_', ' ').toUpperCase()}${vendaId != null ? ' • Venda #$vendaId' : ''}',
        subtitulo: [
          if (forma.isNotEmpty) 'Pgto: $forma',
          if (just.isNotEmpty) just,
        ].join(' • '),
        detalheValor: 'R\$ ${valor.toStringAsFixed(2)}',
        dataHora: DateTime.tryParse((map['criado_em'] ?? '').toString()),
        responsavel: colab?['nome_completo']?.toString(),
      );
    }).toList();
  }

  Future<List<HistoricoMovimentacaoItem>> _buscarHistoricoTecnico({
    int? colaboradorId,
    required int limite,
  }) async {
    var query = _client
        .from('movimentacoes_estoque')
        .select('''
          id,
          tipo_movimentacao,
          motivo,
          quantidade,
          custo_unitario,
          documento_referencia,
          criado_em,
          produtos ( id, codigo_interno, nome, unidade_medida ),
          colaboradores ( id, nome_completo )
        ''')
        .eq('tipo_movimentacao', 'saida')
        .neq('motivo', 'venda pdv');

    if (colaboradorId != null && colaboradorId > 0) {
      query = query.eq('colaborador_id', colaboradorId);
    }

    final rows = await query.order('criado_em', ascending: false).limit(limite);
    return _mapearLinhasEstoque(rows as List);
  }

  Future<List<HistoricoMovimentacaoItem>> _buscarHistoricoGerente({
    required int limite,
  }) async {
    final estoqueRows = await _client
        .from('movimentacoes_estoque')
        .select('''
          id,
          tipo_movimentacao,
          motivo,
          quantidade,
          custo_unitario,
          documento_referencia,
          criado_em,
          produtos ( id, codigo_interno, nome, unidade_medida ),
          colaboradores ( id, nome_completo )
        ''')
        .order('criado_em', ascending: false)
        .limit(limite);

    return _mapearLinhasEstoque(estoqueRows as List);
  }

  Future<List<HistoricoMovimentacaoItem>> _buscarHistoricoAdministrador({
    required int limite,
  }) async {
    final estoqueFuture = _client
        .from('movimentacoes_estoque')
        .select('''
          id,
          tipo_movimentacao,
          motivo,
          quantidade,
          custo_unitario,
          documento_referencia,
          criado_em,
          produtos ( id, codigo_interno, nome, unidade_medida ),
          colaboradores ( id, nome_completo )
        ''')
        .order('criado_em', ascending: false)
        .limit(limite);

    final caixaFuture = _client
        .from('movimentacoes_caixa')
        .select('''
          id,
          caixa_id,
          venda_id,
          tipo_lancamento,
          forma_pagamento,
          valor,
          justificativa,
          criado_em,
          colaboradores ( id, nome_completo )
        ''')
        .order('criado_em', ascending: false)
        .limit(limite);

    final results = await Future.wait([estoqueFuture, caixaFuture]);
    final itensEstoque = _mapearLinhasEstoque(results[0] as List);

    final itensCaixa = (results[1] as List).map((raw) {
      final map = Map<String, dynamic>.from(raw);
      final colab = map['colaboradores'] as Map<String, dynamic>?;
      final tipo = (map['tipo_lancamento'] ?? 'lancamento').toString();
      final forma = (map['forma_pagamento'] ?? '').toString();
      final valor = (map['valor'] as num?)?.toDouble() ?? 0.0;
      final just = (map['justificativa'] ?? '').toString();
      final vendaId = map['venda_id'];

      return HistoricoMovimentacaoItem(
        origem: 'caixa',
        id: 'CX-${map['id']}',
        tipo: tipo,
        titulo:
            '[CAIXA] ${tipo.replaceAll('_', ' ').toUpperCase()}${vendaId != null ? ' • Venda #$vendaId' : ''}',
        subtitulo: [
          if (forma.isNotEmpty) 'Pgto: $forma',
          if (just.isNotEmpty) just,
        ].join(' • '),
        detalheValor: 'R\$ ${valor.toStringAsFixed(2)}',
        dataHora: DateTime.tryParse((map['criado_em'] ?? '').toString()),
        responsavel: colab?['nome_completo']?.toString(),
      );
    }).toList();

    final combinados = [...itensEstoque, ...itensCaixa]
      ..sort((a, b) {
        final da = a.dataHora ?? DateTime.fromMillisecondsSinceEpoch(0);
        final db = b.dataHora ?? DateTime.fromMillisecondsSinceEpoch(0);
        return db.compareTo(da);
      });

    return combinados.take(limite).toList();
  }

  List<HistoricoMovimentacaoItem> _mapearLinhasEstoque(List rows) {
    return rows.map((raw) {
      final map = Map<String, dynamic>.from(raw);
      final prod = map['produtos'] as Map<String, dynamic>?;
      final colab = map['colaboradores'] as Map<String, dynamic>?;

      final tipoMov = (map['tipo_movimentacao'] ?? 'mov').toString();
      final motivo = (map['motivo'] ?? '').toString();
      final nomeProd = (prod?['nome'] ?? 'Produto').toString();
      final unid = (prod?['unidade_medida'] ?? 'un').toString();
      final qtd = (map['quantidade'] as num?)?.toDouble() ?? 0.0;
      final ref = (map['documento_referencia'] ?? '').toString();

      return HistoricoMovimentacaoItem(
        origem: 'estoque',
        id: 'EST-${map['id']}',
        tipo: tipoMov,
        titulo: '${tipoMov.toUpperCase()} • $nomeProd',
        subtitulo: [
          if (motivo.isNotEmpty) 'Motivo: $motivo',
          if (ref.isNotEmpty) 'Ref: $ref',
        ].join(' • '),
        detalheValor: '${qtd.toStringAsFixed(0)} $unid',
        dataHora: DateTime.tryParse((map['criado_em'] ?? '').toString()),
        responsavel: colab?['nome_completo']?.toString(),
      );
    }).toList();
  }
}