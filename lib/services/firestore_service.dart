import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/perfil.dart';
import '../models/proyecto.dart';
import '../models/sesion.dart';

/// Operaciones CRUD contra Cloud Firestore.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usuarios =>
      _db.collection('usuarios');
  CollectionReference<Map<String, dynamic>> get _sesiones =>
      _db.collection('sesiones');
  CollectionReference<Map<String, dynamic>> get _proyectos =>
      _db.collection('proyectos');

  // ---------- Perfil ----------
  Stream<Perfil> perfil(String uid, {String nombrePorDefecto = 'Participante'}) {
    return _usuarios.doc(uid).snapshots().map((doc) {
      final d = doc.data();
      return Perfil(
        nombre: d?['nombre'] as String? ?? nombrePorDefecto,
        rol: d?['rol'] as String? ?? 'participante',
      );
    });
  }

  // ---------- Sesiones (CRUD del facilitador) ----------
  /// Recuperación (Read): todas las sesiones ordenadas por fecha.
  Stream<List<Sesion>> sesiones() {
    return _sesiones
        .orderBy('fecha')
        .snapshots()
        .map((q) => q.docs.map(Sesion.desdeDoc).toList());
  }

  /// Recuperación (Read): la siguiente sesión a partir de hoy.
  Stream<Sesion?> proximaSesion() {
    return _sesiones
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('fecha')
        .limit(1)
        .snapshots()
        .map((q) => q.docs.isEmpty ? null : Sesion.desdeDoc(q.docs.first));
  }

  /// Agregar (Create).
  Future<void> crearSesion(Sesion sesion, String uid) async {
    await _sesiones.add(sesion.aMapa(uid));
  }

  /// Actualización (Update).
  Future<void> actualizarSesion(Sesion sesion, String uid) async {
    await _sesiones.doc(sesion.id).set(sesion.aMapa(uid));
  }

  /// Borrado (Delete).
  Future<void> borrarSesion(String id) async {
    await _sesiones.doc(id).delete();
  }

  // ---------- Proyectos de la galería (CRUD del participante) ----------
  Stream<List<Proyecto>> proyectos() {
    return _proyectos
        .orderBy('creado', descending: true)
        .snapshots()
        .map((q) => q.docs.map(Proyecto.desdeDoc).toList());
  }

  Stream<int> totalDeProyectosDe(String uid) {
    return _proyectos
        .where('autorId', isEqualTo: uid)
        .snapshots()
        .map((q) => q.size);
  }

  Future<void> crearProyecto({
    required String titulo,
    required String descripcion,
    required String modulo,
    required String autorId,
    required String autorNombre,
  }) async {
    await _proyectos.add({
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'modulo': modulo,
      'autorId': autorId,
      'autorNombre': autorNombre,
      'creado': FieldValue.serverTimestamp(),
    });
  }

  Future<void> actualizarProyecto(
    String id, {
    required String titulo,
    required String descripcion,
    required String modulo,
  }) async {
    await _proyectos.doc(id).update({
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'modulo': modulo,
    });
  }

  Future<void> borrarProyecto(String id) async {
    await _proyectos.doc(id).delete();
  }
}
