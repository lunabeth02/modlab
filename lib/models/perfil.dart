/// Datos del usuario guardados en la colección "usuarios".
class Perfil {
  final String nombre;
  final String rol; // 'participante' o 'facilitador'

  const Perfil({required this.nombre, required this.rol});

  bool get esFacilitador => rol == 'facilitador';
}
