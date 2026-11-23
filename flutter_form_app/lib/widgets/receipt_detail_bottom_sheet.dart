import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/policy_model.dart';
import '../utils/formatters.dart';
import 'receipt_status_style.dart';

/// Opens the receipt detail.
///
/// Wide layouts (≥ 720 px) get a centered M3 dialog; narrow layouts get a
/// draggable bottom sheet. When [policy] is given the detail also shows the
/// policy context and lets the user step to the previous / next receipt.
Future<void> showReceiptDetailSheet(
  BuildContext context,
  ReceiptItem receipt, {
  PolicyData? policy,
  void Function(ReceiptItem receipt)? onPaymentRegistered,
}) {
  final wide = MediaQuery.sizeOf(context).width >= 720;

  if (wide) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 600, maxHeight: MediaQuery.sizeOf(context).height * 0.88),
          child: _ReceiptDetail(
            initial: receipt,
            policy: policy,
            onPaymentRegistered: onPaymentRegistered,
            isDialog: true,
          ),
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 1,
      builder: (context, controller) => _ReceiptDetail(
        initial: receipt,
        policy: policy,
        onPaymentRegistered: onPaymentRegistered,
        scrollController: controller,
        isDialog: false,
      ),
    ),
  );
}

class _ReceiptDetail extends StatefulWidget {
  final ReceiptItem initial;
  final PolicyData? policy;
  final void Function(ReceiptItem)? onPaymentRegistered;
  final ScrollController? scrollController;
  final bool isDialog;

  const _ReceiptDetail({
    required this.initial,
    required this.policy,
    required this.onPaymentRegistered,
    required this.isDialog,
    this.scrollController,
  });

  @override
  State<_ReceiptDetail> createState() => _ReceiptDetailState();
}

class _ReceiptDetailState extends State<_ReceiptDetail> {
  late ReceiptItem _receipt = widget.initial;

  List<ReceiptItem> get _all => widget.policy?.recibos ?? [_receipt];
  int get _index => _all.indexOf(_receipt);

  void _go(int delta) {
    final i = _index + delta;
    if (i >= 0 && i < _all.length) setState(() => _receipt = _all[i]);
  }

  String _summaryText() {
    final r = _receipt;
    final p = widget.policy;
    return [
      if (p != null) 'Póliza: ${p.polizaId}',
      'Recibo: ${r.reciboNumber} de ${_all.length}',
      'Periodo: ${r.vigenciaDel} al ${r.vigenciaAl}',
      'Importe: ${r.formattedAmount}',
      'Estatus: ${ReceiptStatusStyle.of(context, r.estatus).label}',
      if (r.fechaPago != null) 'Fecha de pago: ${r.fechaPago}',
      if (r.formaPago != null) 'Forma de pago: ${r.formaPago}',
      if (r.uuidComplemento != null) 'UUID: ${r.uuidComplemento}',
      if (r.folioComplemento != null) 'Folio: ${r.folioComplemento}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final r = _receipt;
    final policy = widget.policy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Header(
          receipt: r,
          index: _index,
          count: _all.length,
          policyId: policy?.polizaId,
          onPrev: _index > 0 ? () => _go(-1) : null,
          onNext: _index < _all.length - 1 ? () => _go(1) : null,
          onClose: widget.isDialog ? () => Navigator.pop(context) : null,
        ),
        Flexible(
          child: ListView(
            controller: widget.scrollController,
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              _AmountHero(receipt: r, policy: policy),
              const SizedBox(height: 20),
              _PeriodTimeline(receipt: r),
              const SizedBox(height: 24),
              _Section(
                title: 'Pago',
                icon: Icons.payments_outlined,
                children: r.isPaid
                    ? [
                        _InfoRow(
                          icon: Icons.event_available_outlined,
                          label: 'Fecha de pago',
                          value: Fmt.long(r.fechaPago),
                        ),
                        _InfoRow(
                          icon: Icons.account_balance_outlined,
                          label: 'Forma de pago',
                          value: _paymentMethod(r.formaPago),
                        ),
                        if (r.diasAntesFinPeriodo != null)
                          _InfoRow(
                            icon: Icons.timer_outlined,
                            label: 'Anticipación',
                            value: '${r.diasAntesFinPeriodo} días antes del fin del periodo',
                          ),
                      ]
                    : [
                        const _InfoRow(
                          icon: Icons.hourglass_empty_rounded,
                          label: 'Pago',
                          value: 'Aún no se registra un pago para este recibo',
                        ),
                      ],
              ),
              if (r.uuidComplemento != null || r.folioComplemento != null) ...[
                const SizedBox(height: 16),
                _Section(
                  title: 'Comprobante fiscal (CFDI)',
                  icon: Icons.receipt_long_outlined,
                  children: [
                    if (r.uuidComplemento != null)
                      _InfoRow(
                        icon: Icons.fingerprint,
                        label: 'UUID complemento de pago',
                        value: r.uuidComplemento!,
                        monospace: true,
                        copyable: true,
                      ),
                    if (r.folioComplemento != null)
                      _InfoRow(icon: Icons.tag, label: 'Folio complemento', value: r.folioComplemento!, copyable: true),
                  ],
                ),
              ],
              if (policy != null) ...[
                const SizedBox(height: 16),
                _Section(
                  title: 'Póliza',
                  icon: Icons.shield_outlined,
                  children: [
                    _InfoRow(
                      icon: Icons.badge_outlined,
                      label: 'Número de póliza',
                      value: policy.polizaId,
                      copyable: true,
                    ),
                    _InfoRow(icon: Icons.person_outline, label: 'Titular', value: _titleCase(policy.titular)),
                    _InfoRow(
                      icon: Icons.groups_outlined,
                      label: 'Asegurados (${policy.asegurados.length})',
                      valueWidget: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final a in policy.asegurados)
                            Chip(
                              label: Text(_titleCase(a)),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                        ],
                      ),
                    ),
                    _InfoRow(icon: Icons.repeat_rounded, label: 'Frecuencia de pago', value: policy.formaPago),
                    _InfoRow(
                      icon: Icons.date_range_outlined,
                      label: 'Vigencia de la póliza',
                      value: Fmt.range(policy.inicioVigencia, policy.finVigencia),
                    ),
                  ],
                ),
              ],
              if (r.notas != null && r.notas!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _Section(
                  title: 'Notas',
                  icon: Icons.sticky_note_2_outlined,
                  children: [_InfoRow(icon: Icons.notes, label: 'Comentario', value: r.notas!)],
                ),
              ],
            ],
          ),
        ),
        _ActionBar(
          receipt: r,
          summary: _summaryText,
          onRegister: widget.onPaymentRegistered == null || r.isPaid
              ? null
              : () {
                  Navigator.pop(context);
                  widget.onPaymentRegistered!(r);
                },
        ),
      ],
    );
  }

  static String _paymentMethod(String? raw) {
    if (raw == null) return '—';
    final m = RegExp(r'^(\d+)\s+(.*)$').firstMatch(raw);
    return m == null ? raw : '${m.group(2)} (clave SAT ${m.group(1)})';
  }

  static String _titleCase(String s) =>
      s.toLowerCase().split(' ').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
}

// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final ReceiptItem receipt;
  final int index;
  final int count;
  final String? policyId;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onClose;

  const _Header({
    required this.receipt,
    required this.index,
    required this.count,
    required this.policyId,
    required this.onPrev,
    required this.onNext,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, onClose != null ? 20 : 0, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [if (policyId != null) 'Póliza $policyId', 'Recibo ${index + 1} de $count'].join('  ·  '),
                  style: muted,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Recibo #${receipt.reciboNumber}',
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ReceiptStatusPill(status: receipt.estatus),
                  ],
                ),
              ],
            ),
          ),
          if (count > 1) ...[
            IconButton(tooltip: 'Recibo anterior', onPressed: onPrev, icon: const Icon(Icons.chevron_left_rounded)),
            IconButton(tooltip: 'Recibo siguiente', onPressed: onNext, icon: const Icon(Icons.chevron_right_rounded)),
          ],
          if (onClose != null) IconButton(tooltip: 'Cerrar', onPressed: onClose, icon: const Icon(Icons.close_rounded)),
        ],
      ),
    );
  }
}

class _AmountHero extends StatelessWidget {
  final ReceiptItem receipt;
  final PolicyData? policy;

  const _AmountHero({required this.receipt, required this.policy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final share = policy == null || policy!.totalAnualEstimado == 0
        ? null
        : receipt.importe / policy!.totalAnualEstimado;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Importe del recibo',
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    receipt.formattedAmount,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pesos mexicanos (MXN)',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
          if (share != null)
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: share,
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surface.withValues(alpha: 0.6),
                      color: scheme.primary,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(share * 100).toStringAsFixed(1)}%',
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text('del año', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Coverage period as a horizontal timeline with a marker for the payment
/// date (paid) or today (pending).
class _PeriodTimeline extends StatelessWidget {
  final ReceiptItem receipt;

  const _PeriodTimeline({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = ReceiptStatusStyle.of(context, receipt.estatus);
    final start = Fmt.parse(receipt.vigenciaDel);
    final end = Fmt.parse(receipt.vigenciaAl);
    final days = Fmt.daysBetween(receipt.vigenciaDel, receipt.vigenciaAl);

    double? marker;
    String caption;
    if (start != null && end != null && end.isAfter(start)) {
      final span = end.difference(start).inMinutes;
      if (receipt.isPaid && Fmt.parse(receipt.fechaPago) != null) {
        final paid = Fmt.parse(receipt.fechaPago)!;
        marker = (paid.difference(start).inMinutes / span).clamp(0.0, 1.0);
        caption = 'Pagado el ${Fmt.short(receipt.fechaPago)}';
      } else {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        if (today.isBefore(start)) {
          caption = 'El periodo inicia en ${start.difference(today).inDays} días';
        } else if (today.isAfter(end)) {
          caption = 'El periodo terminó hace ${today.difference(end).inDays} días';
        } else {
          marker = today.difference(start).inMinutes / span;
          caption = 'Quedan ${end.difference(today).inDays} días del periodo';
        }
      }
    } else {
      caption = 'Periodo: ${receipt.vigenciaDel} – ${receipt.vigenciaAl}';
    }

    final labelStyle = theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);
    final dateStyle = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.date_range_outlined, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Text('Periodo de cobertura', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            if (days != null)
              Text('$days días', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            const dot = 14.0;
            return SizedBox(
              height: dot,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  if (marker != null)
                    Container(
                      width: c.maxWidth * marker,
                      height: 6,
                      decoration: BoxDecoration(
                        color: receipt.isPaid ? status.accent : scheme.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  if (marker != null)
                    Positioned(
                      left: (c.maxWidth * marker - dot / 2).clamp(0.0, c.maxWidth - dot),
                      child: Container(
                        width: dot,
                        height: dot,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: receipt.isPaid ? status.accent : scheme.primary, width: 3),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inicio', style: labelStyle),
                Text(Fmt.short(receipt.vigenciaDel), style: dateStyle),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Fin', style: labelStyle),
                Text(Fmt.short(receipt.vigenciaAl), style: dateStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              receipt.isPaid ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
              size: 16,
              color: receipt.isPaid ? status.accent : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(caption, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _Section({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Card.filled(
          margin: EdgeInsets.zero,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 52, color: scheme.outlineVariant.withValues(alpha: 0.6)),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;
  final bool monospace;
  final bool copyable;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
    this.monospace = false,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, copyable ? 4 : 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                valueWidget ??
                    SelectableText(
                      value ?? '—',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontFamily: monospace ? 'monospace' : null,
                        fontSize: monospace ? 14 : null,
                        letterSpacing: monospace ? 0.2 : null,
                      ),
                    ),
              ],
            ),
          ),
          if (copyable && value != null) _CopyButton(text: value!, label: label),
        ],
      ),
    );
  }
}

/// Copy icon that confirms inline (swaps to a check) instead of a snackbar,
/// which would otherwise appear behind the modal.
class _CopyButton extends StatefulWidget {
  final String text;
  final String label;

  const _CopyButton({required this.text, required this.label});

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: _copied ? 'Copiado' : 'Copiar ${widget.label.toLowerCase()}',
      onPressed: _copy,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: _copied
            ? Icon(Icons.check_rounded, key: const ValueKey('ok'), size: 20, color: scheme.primary)
            : Icon(Icons.content_copy_rounded, key: const ValueKey('copy'), size: 18, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final ReceiptItem receipt;
  final String Function() summary;
  final VoidCallback? onRegister;

  const _ActionBar({required this.receipt, required this.summary, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Row(
          children: [
            Expanded(child: _CopySummaryButton(summary: summary)),
            if (onRegister != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onRegister,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Registrar pago'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CopySummaryButton extends StatefulWidget {
  final String Function() summary;

  const _CopySummaryButton({required this.summary});

  @override
  State<_CopySummaryButton> createState() => _CopySummaryButtonState();
}

class _CopySummaryButtonState extends State<_CopySummaryButton> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: widget.summary()));
        if (!mounted) return;
        setState(() => _copied = true);
        _timer?.cancel();
        _timer = Timer(const Duration(milliseconds: 1600), () {
          if (mounted) setState(() => _copied = false);
        });
      },
      icon: Icon(_copied ? Icons.check_rounded : Icons.content_copy_rounded, size: 18),
      label: Text(_copied ? 'Copiado' : 'Copiar resumen'),
    );
  }
}
