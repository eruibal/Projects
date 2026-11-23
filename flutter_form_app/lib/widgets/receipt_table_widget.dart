import 'package:flutter/material.dart';
import '../models/policy_model.dart';
import 'receipt_detail_bottom_sheet.dart';

class ReceiptTableWidget extends StatelessWidget {
  final List<ReceiptItem> recibos;
  final Function(ReceiptItem) onReceiptTap;

  const ReceiptTableWidget({
    super.key,
    required this.recibos,
    required this.onReceiptTap,
  });

  @override
  Widget build(BuildContext context) {
    const navyHeader = Color(0xFF1B365D);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(navyHeader),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          dataRowMinHeight: 44,
          dataRowMaxHeight: 52,
          columnSpacing: 20,
          border: TableBorder.all(
            color: const Color(0xFFE2E8F0),
            width: 0.5,
          ),
          columns: const [
            DataColumn(label: Text('Recibo', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Vigencia del', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Vigencia al', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Importe (MXN)', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Fecha de pago', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Días antes', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Estatus', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Forma de pago', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('UUID complemento', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Folio complemento', style: TextStyle(color: Colors.white))),
          ],
          rows: [
            ...recibos.map((r) {
              return DataRow(
                onSelectChanged: (_) => onReceiptTap(r),
                cells: [
                  DataCell(Text('${r.reciboNumber}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(r.vigenciaDel)),
                  DataCell(Text(r.vigenciaAl)),
                  DataCell(
                    Text(
                      r.formattedAmount,
                      style: TextStyle(
                        color: r.isPaid ? const Color(0xFF0D6EFD) : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      r.fechaPago ?? '-',
                      style: const TextStyle(color: Color(0xFF0D6EFD)),
                    ),
                  ),
                  DataCell(Text(r.diasAntesFinPeriodo?.toString() ?? '-')),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: r.isPaid ? const Color(0xFFD4EDDA) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        r.isPaid ? 'Pagado' : 'Por vencer',
                        style: TextStyle(
                          color: r.isPaid ? const Color(0xFF155724) : const Color(0xFF495057),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  DataCell(Text(r.formaPago ?? '-')),
                  DataCell(
                    SizedBox(
                      width: 140,
                      child: Text(
                        r.uuidComplemento ?? '-',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                      ),
                    ),
                  ),
                  DataCell(Text(r.folioComplemento ?? '-', style: const TextStyle(fontSize: 12))),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
