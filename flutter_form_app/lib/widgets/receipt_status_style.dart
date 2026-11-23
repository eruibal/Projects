import 'package:flutter/material.dart';
import '../models/policy_model.dart';

/// Material 3 style tokens for a receipt's payment status.
///
/// M3 has no built-in "success" or "warning" role, so paid / upcoming use
/// harmonized custom tones, while overdue uses the scheme's error role.
class ReceiptStatusStyle {
  final String label;
  final IconData icon;
  final Color container;
  final Color onContainer;
  final Color accent;

  const ReceiptStatusStyle({
    required this.label,
    required this.icon,
    required this.container,
    required this.onContainer,
    required this.accent,
  });

  factory ReceiptStatusStyle.of(BuildContext context, PaymentStatus status) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    switch (status) {
      case PaymentStatus.pagado:
        return ReceiptStatusStyle(
          label: 'Pagado',
          icon: Icons.check_circle_rounded,
          container: dark ? const Color(0xFF1E4D2B) : const Color(0xFFDCF5E3),
          onContainer: dark ? const Color(0xFFB7F0C6) : const Color(0xFF0F5223),
          accent: dark ? const Color(0xFF6FD08C) : const Color(0xFF1E8E3E),
        );
      case PaymentStatus.porVencer:
        return ReceiptStatusStyle(
          label: 'Por vencer',
          icon: Icons.schedule_rounded,
          container: scheme.surfaceContainerHighest,
          onContainer: scheme.onSurfaceVariant,
          accent: scheme.outline,
        );
      case PaymentStatus.vencido:
        return ReceiptStatusStyle(
          label: 'Vencido',
          icon: Icons.error_rounded,
          container: scheme.errorContainer,
          onContainer: scheme.onErrorContainer,
          accent: scheme.error,
        );
    }
  }
}

/// Compact pill showing a receipt's status: icon + label on a tonal container.
class ReceiptStatusPill extends StatelessWidget {
  final PaymentStatus status;
  final bool dense;

  const ReceiptStatusPill({super.key, required this.status, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final style = ReceiptStatusStyle.of(context, status);
    final text = Theme.of(context).textTheme.labelMedium;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 3 : 5),
      decoration: BoxDecoration(color: style.container, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: dense ? 14 : 16, color: style.onContainer),
          const SizedBox(width: 4),
          Text(
            style.label,
            style: text?.copyWith(color: style.onContainer, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
