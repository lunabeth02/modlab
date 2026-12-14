const _dias = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// Ejemplo: "jueves 7 ene · 7:00 p. m."
String fechaTexto(DateTime f) {
  final hora = f.hour % 12 == 0 ? 12 : f.hour % 12;
  final minutos = f.minute.toString().padLeft(2, '0');
  final ampm = f.hour < 12 ? 'a. m.' : 'p. m.';
  return '${_dias[f.weekday - 1]} ${f.day} ${_meses[f.month - 1]} · $hora:$minutos $ampm';
}
