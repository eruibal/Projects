import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/policy_model.dart';

void showReceiptDetailSheet(BuildContext context, ReceiptItem receipt, VoidCallback onPaymentRegistered) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Detalle de Recibo #${receipt.reciboNumber}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),
            _infoRow('Importe Total:', receipt.formattedAmount, isBold: true),
            _infoRow('Vigencia:', '${receipt.vigenciaDel} al ${receipt.vigenciaAl}'),
            _infoRow('Estatus:', receipt.isPaid ? 'Pagado' : 'Por vencer'),
            if (receipt.isPaid) ...[
              _infoRow('Fecha de Pago:', receipt.fechaPago ?? '-'),
              _infoRow('Forma de Pago:', receipt.formaPago ?? '-'),
              if (receipt.uuidComplemento != null) ...[
                const SizedBox(height: 8),
                const Text('UUID Complemento SAT:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        receipt.uuidComplemento!,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: receipt.uuidComplemento!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('UUID copiado al portapapeles')),
                        );
                      },
                    ),
                  ],
                ),
              ],
              if (receipt.folioComplemento != null)
                _infoRow('Folio Complemento:', receipt.folioComplemento!),
            ],
            const SizedBox(height: 24),
            if (!receipt.isPaid)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onPaymentRegistered();
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Registrar Pago de este Recibo'),
                ),
              ),
          ],
        ),
      );
    },
  );
}

Widget _infoRow(String label, String value, {bool isBold = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B))),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    ),
  );
}
