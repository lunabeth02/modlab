import 'package:cloud_firestore/cloud_firestore.dart';

/// Una sesión del taller (colección "sesiones").
class Sesion {
  final String id;
  final String titulo;
  final String descripcion;
  final DateTime fecha;
  final String enlace;

  const Sesion({
    this.id = '',
    required this.titulo,
    required this.descripcion,
    required this.fecha,
    required this.enlace,
  });

  factory Sesion.desdeDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Sesion(
      id: doc.id,
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      fecha: (d['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      enlace: d['enlace'] as String? ?? '',
    );
  }

  Map<String, dynamic> aMapa(String creadoPor) => {
        'titulo': titulo,
        'descripcion': descripcion,
        'fecha': Timestamp.fromDate(fecha),
        'enlace': enlace,
        'creadoPor': creadoPor,
      };
}
