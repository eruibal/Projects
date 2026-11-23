import 'package:intl/intl.dart';

/// Formatting helpers for the dd/MM/yyyy strings used in the policy data.
class Fmt {
  Fmt._();

  static const _months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
  static const _monthsLong = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static final _currency = NumberFormat.currency(locale: 'es_MX', symbol: r'$');

  /// Parses `dd/MM/yyyy`; returns null if the string is not a valid date.
  static DateTime? parse(String? value) {
    if (value == null) return null;
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  /// `05 jun 2026` (falls back to the raw string if it can't be parsed).
  static String short(String? value) {
    final d = parse(value);
    if (d == null) return value ?? '—';
    return '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
  }

  /// `5 de junio de 2026`.
  static String long(String? value) {
    final d = parse(value);
    if (d == null) return value ?? '—';
    return '${d.day} de ${_monthsLong[d.month - 1]} de ${d.year}';
  }

  /// `05 jun – 05 jul 2026`, collapsing the year when both ends share it.
  static String range(String from, String to) {
    final a = parse(from);
    final b = parse(to);
    if (a == null || b == null) return '$from – $to';
    final left = '${a.day.toString().padLeft(2, '0')} ${_months[a.month - 1]}';
    return a.year == b.year ? '$left – ${short(to)}' : '${short(from)} – ${short(to)}';
  }

  /// Whole days between two dd/MM/yyyy dates, or null.
  static int? daysBetween(String from, String to) {
    final a = parse(from);
    final b = parse(to);
    if (a == null || b == null) return null;
    return b.difference(a).inDays;
  }

  static String money(double value) => _currency.format(value);
}
