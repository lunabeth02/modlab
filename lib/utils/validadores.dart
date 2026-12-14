/// Validaciones de los formularios. Se usan en la interfaz y se prueban en
/// test/widget_test.dart. Las reglas de Firestore repiten estas reglas del
/// lado del servidor, para que no dependan solo de la app.
class Validadores {
  Validadores._();

  static String? texto(
    String? valor, {
    required String campo,
    int min = 1,
    int max = 80,
  }) {
    final t = (valor ?? '').trim();
    if (t.length < min) {
      return min <= 1
          ? 'Escribe $campo'
          : '$campo debe tener al menos $min caracteres';
    }
    if (t.length > max) return '$campo no puede pasar de $max caracteres';
    return null;
  }

  static String? correo(String? valor) {
    final t = (valor ?? '').trim();
    final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
    return valido ? null : 'Escribe un correo válido';
  }

  static String? contrasena(String? valor) {
    final t = valor ?? '';
    if (t.length < 8) return 'La contraseña debe tener al menos 8 caracteres';
    return null;
  }

  /// El enlace es opcional; si se escribe, debe ser de Discord y usar https.
  static String? enlaceDiscord(String? valor) {
    final t = (valor ?? '').trim();
    if (t.isEmpty) return null;
    final valido = RegExp(r'^https://discord\.(gg|com)/\S+$').hasMatch(t);
    return valido ? null : 'Usa un enlace de Discord (https://discord.gg/...)';
  }
}
