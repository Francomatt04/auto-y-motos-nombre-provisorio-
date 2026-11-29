// Funciones de formato y lectura de números usadas en toda la app.

/// Formatea un monto en pesos: 12345.6 › "$12.346".
String money(num value) {
  final negative = value < 0;
  final rounded = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < rounded.length; i++) {
    if (i > 0 && (rounded.length - i) % 3 == 0) buffer.write('.');
    buffer.write(rounded[i]);
  }
  return '${negative ? '-' : ''}\$$buffer';
}

/// Formatea un número con decimales y coma: 7.25 › "7,3".
String decimal(num value, [int digits = 1]) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

/// Kilómetros con separador de miles: 84200 › "84.200 km".
String kilometers(num value) => '${money(value).substring(1)} km';

/// Lee un número escrito por el usuario ("1.500", "7,5"). Devuelve 0 si no es válido.
double parseNumber(String value) {
  var text = value.trim().replaceAll(r'$', '').replaceAll(' ', '');
  // "1.500" (miles) › 1500 ; "7,5" (decimal) › 7.5
  if (text.contains(',')) {
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text)) {
    text = text.replaceAll('.', '');
  }
  return double.tryParse(text) ?? 0;
}

/// Validador para campos que deben ser números mayores que cero.
String? Function(String?) positiveValidator(String message) =>
    (value) => parseNumber(value ?? '') > 0 ? null : message;

/// Validador para campos de texto obligatorios.
String? requiredValidator(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Completá este campo' : null;

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// "29 nov 2026"
String shortDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// "nov"
String monthName(int month) => _months[month - 1];

/// "1 h 05 min" o "25 min"
String duration(double hours) {
  final totalMinutes = (hours * 60).round();
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '$m min';
  return '$h h ${m.toString().padLeft(2, '0')} min';
}
