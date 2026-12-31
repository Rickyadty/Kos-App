const List<String> indonesianMonths = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Formats a numeric value as Indonesian Rupiah (e.g. `Rp 1.000.000`).
String formatCurrency(num? amount) {
  if (amount == null) return '-';
  final isNegative = amount < 0;
  final rounded = amount.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < rounded.length; i++) {
    final posFromRight = rounded.length - i;
    buffer.write(rounded[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-' : ''}Rp $buffer';
}

/// Formats ISO date string or `YYYY-MM-DD` to Indonesian display date (e.g. `01 September 2026`).
String formatDate(String? dateStr) {
  if (dateStr == null || dateStr.trim().isEmpty) return '-';
  final parsed = DateTime.tryParse(dateStr.trim());
  if (parsed == null) return dateStr;
  final day = parsed.day.toString().padLeft(2, '0');
  final month = indonesianMonths[parsed.month - 1];
  return '$day $month ${parsed.year}';
}

/// Formats `YYYY-MM` period string to Indonesian display format (e.g. `September 2026`).
String formatPeriode(String? periode) {
  if (periode == null || periode.trim().isEmpty) return '-';
  final parts = periode.trim().split('-');
  if (parts.length != 2) return periode;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) {
    return periode;
  }
  return '${indonesianMonths[month - 1]} $year';
}

/// Returns today's local date as `YYYY-MM-DD`.
String getTodayString() {
  final now = DateTime.now();
  return formatDateIso(now);
}

/// Formats a [DateTime] as `YYYY-MM-DD`.
String formatDateIso(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Returns the current local period as `YYYY-MM`.
String getCurrentPeriode() {
  final now = DateTime.now();
  final y = now.year.toString().padLeft(4, '0');
  final m = now.month.toString().padLeft(2, '0');
  return '$y-$m';
}

/// Returns true if the bill is unpaid and its due date is before start of today.
bool isBillOverdue(String? jatuhTempo, String status) {
  if (status != 'belum_bayar' || jatuhTempo == null || jatuhTempo.isEmpty) {
    return false;
  }
  final due = DateTime.tryParse(jatuhTempo);
  if (due == null) return false;
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final dueDateOnly = DateTime(due.year, due.month, due.day);
  return dueDateOnly.isBefore(startOfToday);
}
