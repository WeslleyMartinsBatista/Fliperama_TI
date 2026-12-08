import 'ProdutoModel.dart';

class CaixaSessaoModel {
  final int id;
  final int operadorId;
  final DateTime abertoEm;
  final double saldoInicial;
  final String status;

  const CaixaSessaoModel({
    required this.id,
    required this.operadorId,
    required this.abertoEm,
    required this.saldoInicial,
    required this.status,
  });

  factory CaixaSessaoModel.fromMap(Map<String, dynamic> map) {
    return CaixaSessaoModel(
      id: (map['id'] as num).toInt(),
      operadorId: (map['operador_id'] as num).toInt(),
      abertoEm: DateTime.tryParse(map['aberto_em']?.toString() ?? '') ??
          DateTime.now(),
      saldoInicial: (map['saldo_inicial'] as num?)?.toDouble() ?? 0.0,
      status: (map['status'] ?? 'aberto').toString().toLowerCase(),
    );
  }
}

class ItemCarrinhoPdv {
  final ProdutoModel produto;
  final double quantidade;

  const ItemCarrinhoPdv({
    required this.produto,
    required this.quantidade,
  });

  double get precoUnitario => produto.precoVenda;
  double get subtotal => precoUnitario * quantidade;

  ItemCarrinhoPdv copyWith({double? quantidade}) {
    return ItemCarrinhoPdv(
      produto: produto,
      quantidade: quantidade ?? this.quantidade,
    );
  }
}