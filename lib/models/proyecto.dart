import 'package:cloud_firestore/cloud_firestore.dart';

/// Módulos del taller a los que se puede asociar un proyecto.
const modulosTaller = [
  'Introducción al modding',
  'Scripts en Lua',
  'Bases de Blender',
  'Proyecto final',
];

/// Un proyecto publicado en la galería (colección "proyectos").
class Proyecto {
  final String id;
  final String titulo;
  final String descripcion;
  final String modulo;
  final String autorId;
  final String autorNombre;
  final DateTime? creado;

  const Proyecto({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.modulo,
    required this.autorId,
    required this.autorNombre,
    this.creado,
  });

  factory Proyecto.desdeDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Proyecto(
      id: doc.id,
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      modulo: d['modulo'] as String? ?? '',
      autorId: d['autorId'] as String? ?? '',
      autorNombre: d['autorNombre'] as String? ?? '',
      creado: (d['creado'] as Timestamp?)?.toDate(),
    );
  }
}
