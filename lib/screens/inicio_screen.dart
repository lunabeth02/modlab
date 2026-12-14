import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../models/sesion.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/formato.dart';

/// P2 · Inicio: próxima sesión y resumen del participante.
class InicioScreen extends StatelessWidget {
  const InicioScreen({
    super.key,
    required this.uid,
    required this.perfil,
    required this.irA,
  });

  final String uid;
  final Perfil perfil;
  final ValueChanged<int> irA;

  @override
  Widget build(BuildContext context) {
    final db = FirestoreService.instance;
    return Scaffold(
      appBar: AppBar(title: Text('Hola, ${perfil.nombre}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder<Sesion?>(
            stream: db.proximaSesion(),
            builder: (context, snapshot) {
              final sesion = snapshot.data;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event, color: ambar),
                  title: const Text('Próxima sesión'),
                  subtitle: Text(
                    snapshot.connectionState == ConnectionState.waiting
                        ? 'Cargando…'
                        : sesion == null
                            ? 'Aún no hay sesiones programadas.'
                            : '${sesion.titulo}\n${fechaTexto(sesion.fecha)}',
                  ),
                  isThreeLine: sesion != null,
                  onTap: () => irA(1),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          StreamBuilder<int>(
            stream: db.totalDeProyectosDe(uid),
            builder: (context, snapshot) {
              final total = snapshot.data ?? 0;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.photo_library, color: verdeModLab),
                  title: const Text('Tus proyectos en la galería'),
                  subtitle: Text(total == 1
                      ? '1 proyecto publicado'
                      : '$total proyectos publicados'),
                  onTap: () => irA(2),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge, color: verdeModLab),
              title: const Text('Tu rol'),
              subtitle: Text(perfil.esFacilitador
                  ? 'Facilitador: puedes crear, editar y borrar sesiones.'
                  : 'Participante: puedes publicar y editar tus proyectos.'),
            ),
          ),
        ],
      ),
    );
  }
}
