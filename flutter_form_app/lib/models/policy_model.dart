import 'package:intl/intl.dart';

enum PaymentStatus {
  pagado,
  porVencer,
  vencido,
}

class ReceiptItem {
  final int reciboNumber;
  final String vigenciaDel;
  final String vigenciaAl;
  final double importe;
  final String? fechaPago;
  final int? diasAntesFinPeriodo;
  PaymentStatus estatus;
  final String? formaPago;
  final String? uuidComplemento;
  final String? folioComplemento;
  final String? notas;

  ReceiptItem({
    required this.reciboNumber,
    required this.vigenciaDel,
    required this.vigenciaAl,
    required this.importe,
    this.fechaPago,
    this.diasAntesFinPeriodo,
    required this.estatus,
    this.formaPago,
    this.uuidComplemento,
    this.folioComplemento,
    this.notas,
  });

  bool get isPaid => estatus == PaymentStatus.pagado;

  String get formattedAmount {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: r'$');
    return currency.format(importe);
  }
}

class PolicyData {
  final String polizaId;
  final String titular;
  final List<String> asegurados;
  final String formaPago;
  final String fechaCorte;
  final String inicioVigencia;
  final String finVigencia;
  final List<ReceiptItem> recibos;

  PolicyData({
    required this.polizaId,
    required this.titular,
    required this.asegurados,
    required this.formaPago,
    required this.fechaCorte,
    required this.inicioVigencia,
    required this.finVigencia,
    required this.recibos,
  });

  double get totalAnualEstimado =>
      recibos.fold(0.0, (sum, r) => sum + r.importe);

  double get totalPagado => recibos
      .where((r) => r.isPaid)
      .fold(0.0, (sum, r) => sum + r.importe);

  double get saldoPendiente => totalAnualEstimado - totalPagado;

  String get formattedTotalAnual =>
      NumberFormat.currency(locale: 'es_MX', symbol: r'$').format(totalAnualEstimado);

  String get formattedTotalPagado =>
      NumberFormat.currency(locale: 'es_MX', symbol: r'$').format(totalPagado);

  String get formattedSaldoPendiente =>
      NumberFormat.currency(locale: 'es_MX', symbol: r'$').format(saldoPendiente);

  int get recibosConPagoCount => recibos.where((r) => r.isPaid).length;

  double get porcentajeAvance =>
      totalAnualEstimado > 0 ? (totalPagado / totalAnualEstimado) : 0.0;
}
