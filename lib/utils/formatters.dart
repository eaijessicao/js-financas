/// Formata um valor double como moeda brasileira, ex: 1234.5 -> "R$ 1.234,50"
String formatCurrency(double value) {
  final isNegative = value < 0;
  final absValue = value.abs();
  final fixed = absValue.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];

  final reversed = intPart.split('').reversed.toList();
  final buffer = StringBuffer();
  for (var i = 0; i < reversed.length; i++) {
    if (i > 0 && i % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(reversed[i]);
  }
  final groupedInt = buffer.toString().split('').reversed.join();

  return '${isNegative ? '-' : ''}R\$ $groupedInt,$decPart';
}

/// Formata uma data como dd/MM/yyyy
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

const List<String> monthAbbreviations = [
  'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];

/// Converte uma chave no formato "yyyy-MM" (ex: "2026-06") em "Jun/26"
String formatMonthKey(String key) {
  final parts = key.split('-');
  final month = int.parse(parts[1]);
  final year = parts[0].substring(2);
  return '${monthAbbreviations[month - 1]}/$year';
}
