import 'package:flutter/material.dart';
import '../models/policy_model.dart';
import '../utils/formatters.dart';
import 'receipt_status_style.dart';

/// Minimal Material 3 receipts table: tonal header, hairline dividers,
/// hoverable rows, status filter and a running total.
class ReceiptTableWidget extends StatefulWidget {
  final List<ReceiptItem> recibos;
  final void Function(ReceiptItem) onReceiptTap;

  const ReceiptTableWidget({super.key, required this.recibos, required this.onReceiptTap});

  @override
  State<ReceiptTableWidget> createState() => _ReceiptTableWidgetState();
}

enum _Filter { todos, pagados, pendientes }

class _ReceiptTableWidgetState extends State<ReceiptTableWidget> {
  static const double _minTableWidth = 820;

  _Filter _filter = _Filter.todos;

  List<ReceiptItem> get _visible {
    switch (_filter) {
      case _Filter.todos:
        return widget.recibos;
      case _Filter.pagados:
        return widget.recibos.where((r) => r.isPaid).toList();
      case _Filter.pendientes:
        return widget.recibos.where((r) => !r.isPaid).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visible;

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          _Toolbar(
            filter: _filter,
            total: widget.recibos.length,
            paid: widget.recibos.where((r) => r.isPaid).length,
            onChanged: (f) => setState(() => _filter = f),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth < _minTableWidth ? _minTableWidth : constraints.maxWidth;
                final table = SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      const _HeaderRow(),
                      Divider(height: 1, color: scheme.outlineVariant),
                      Expanded(
                        child: visible.isEmpty
                            ? const _EmptyState()
                            : ListView.separated(
                                itemCount: visible.length,
                                separatorBuilder: (_, _) => Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                                ),
                                itemBuilder: (context, i) => _DataRow(
                                  receipt: visible[i],
                                  totalReceipts: widget.recibos.length,
                                  onTap: () => widget.onReceiptTap(visible[i]),
                                ),
                              ),
                      ),
                      Divider(height: 1, color: scheme.outlineVariant),
                      _FooterRow(receipts: visible),
                    ],
                  ),
                );
                if (width == constraints.maxWidth) return table;
                return Scrollbar(
                  child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: table),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Column layout shared by header, rows and footer.
// ---------------------------------------------------------------------------

class _Cols {
  static const double number = 64;
  static const int period = 30;
  static const int amount = 18;
  static const int paidOn = 20;
  static const int status = 16;
  static const int voucher = 22;
  static const double trailing = 40;
}

class _Toolbar extends StatelessWidget {
  final _Filter filter;
  final int total;
  final int paid;
  final ValueChanged<_Filter> onChanged;

  const _Toolbar({required this.filter, required this.total, required this.paid, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          spacing: 16,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Recibos', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '$paid de $total pagados',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            SegmentedButton<_Filter>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: _Filter.todos, label: Text('Todos ($total)')),
                ButtonSegment(value: _Filter.pagados, label: Text('Pagados ($paid)')),
                ButtonSegment(value: _Filter.pendientes, label: Text('Pendientes (${total - paid})')),
              ],
              selected: {filter},
              onSelectionChanged: (s) => onChanged(s.first),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    );
    Widget cell(String t, {TextAlign align = TextAlign.start}) =>
        Text(t.toUpperCase(), style: style, textAlign: align, overflow: TextOverflow.ellipsis);

    return Container(
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: _Cols.number,
            child: Center(child: cell('#')),
          ),
          Expanded(flex: _Cols.period, child: cell('Periodo')),
          Expanded(
            flex: _Cols.amount,
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: cell('Importe', align: TextAlign.end),
            ),
          ),
          Expanded(flex: _Cols.paidOn, child: cell('Fecha de pago')),
          Expanded(flex: _Cols.status, child: cell('Estatus')),
          Expanded(flex: _Cols.voucher, child: cell('Comprobante')),
          const SizedBox(width: _Cols.trailing),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final ReceiptItem receipt;
  final int totalReceipts;
  final VoidCallback onTap;

  const _DataRow({required this.receipt, required this.totalReceipts, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final body = theme.textTheme.bodyMedium;
    final status = ReceiptStatusStyle.of(context, receipt.estatus);
    const tabular = [FontFeature.tabularFigures()];

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        hoverColor: scheme.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: _Cols.number,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: receipt.isPaid ? status.container : scheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${receipt.reciboNumber}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: receipt.isPaid ? status.onContainer : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: _Cols.period,
                child: _TwoLine(
                  primary: Fmt.range(receipt.vigenciaDel, receipt.vigenciaAl),
                  secondary: 'Recibo ${receipt.reciboNumber} de $totalReceipts',
                  primaryStyle: body,
                  secondaryStyle: muted,
                ),
              ),
              Expanded(
                flex: _Cols.amount,
                child: Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: Text(
                    receipt.formattedAmount,
                    textAlign: TextAlign.end,
                    style: body?.copyWith(fontWeight: FontWeight.w600, fontFeatures: tabular),
                  ),
                ),
              ),
              Expanded(
                flex: _Cols.paidOn,
                child: receipt.fechaPago == null
                    ? Text('—', style: muted)
                    : _TwoLine(
                        primary: Fmt.short(receipt.fechaPago),
                        secondary: receipt.diasAntesFinPeriodo == null
                            ? null
                            : '${receipt.diasAntesFinPeriodo} días antes',
                        primaryStyle: body,
                        secondaryStyle: muted,
                      ),
              ),
              Expanded(
                flex: _Cols.status,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ReceiptStatusPill(status: receipt.estatus, dense: true),
                ),
              ),
              Expanded(
                flex: _Cols.voucher,
                child: receipt.folioComplemento == null
                    ? Text('—', style: muted)
                    : _TwoLine(
                        primary: receipt.folioComplemento!,
                        secondary: _paymentMethodLabel(receipt.formaPago),
                        primaryStyle: body?.copyWith(fontFeatures: tabular),
                        secondaryStyle: muted,
                      ),
              ),
              SizedBox(
                width: _Cols.trailing,
                child: Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "03 Transferencia electrónica" → "Transferencia electrónica".
  static String? _paymentMethodLabel(String? raw) {
    if (raw == null) return null;
    return raw.replaceFirst(RegExp(r'^\d+\s+'), '');
  }
}

class _TwoLine extends StatelessWidget {
  final String primary;
  final String? secondary;
  final TextStyle? primaryStyle;
  final TextStyle? secondaryStyle;

  const _TwoLine({required this.primary, this.secondary, this.primaryStyle, this.secondaryStyle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(primary, style: primaryStyle, overflow: TextOverflow.ellipsis),
          if (secondary != null) ...[
            const SizedBox(height: 2),
            Text(secondary!, style: secondaryStyle, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}

class _FooterRow extends StatelessWidget {
  final List<ReceiptItem> receipts;

  const _FooterRow({required this.receipts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = receipts.fold<double>(0, (s, r) => s + r.importe);
    return Container(
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const SizedBox(width: _Cols.number),
          Expanded(
            flex: _Cols.period,
            child: Text(
              'Total · ${receipts.length} ${receipts.length == 1 ? 'recibo' : 'recibos'}',
              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            flex: _Cols.amount,
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Text(
                Fmt.money(total),
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const Spacer(flex: _Cols.paidOn + _Cols.status + _Cols.voucher),
          const SizedBox(width: _Cols.trailing),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: theme.colorScheme.outline),
          const SizedBox(height: 8),
          Text(
            'Sin recibos en este filtro',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
