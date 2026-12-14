import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../models/sesion.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/formato.dart';
import 'sesion_form_screen.dart';

/// P3 · Sesiones: lista (Read) y, para el facilitador, Create/Update/Delete.
class SesionesScreen extends StatelessWidget {
  const SesionesScreen({super.key, required this.uid, required this.perfil});

  final String uid;
  final Perfil perfil;

  Future<void> _abrirFormulario(BuildContext context, [Sesion? sesion]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SesionFormScreen(uid: uid, sesion: sesion),
      ),
    );
  }

  Future<void> _borrar(BuildContext context, Sesion sesion) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar sesión'),
        content: Text('¿Seguro que quieres borrar "${sesion.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await FirestoreService.instance.borrarSesion(sesion.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Sesión borrada')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthService.mensajeDeError(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sesiones')),
      floatingActionButton: perfil.esFacilitador
          ? FloatingActionButton.extended(
              onPressed: () => _abrirFormulario(context),
              icon: const Icon(Icons.add),
              label: const Text('Nueva sesión'),
            )
          : null,
      body: StreamBuilder<List<Sesion>>(
        stream: FirestoreService.instance.sesiones(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(AuthService.mensajeDeError(snapshot.error!)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sesiones = snapshot.data!;
          if (sesiones.isEmpty) {
            return const Center(child: Text('Aún no hay sesiones.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: sesiones.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final s = sesiones[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event, color: verdeModLab),
                  title: Text(s.titulo),
                  subtitle: Text(
                    s.descripcion.isEmpty
                        ? fechaTexto(s.fecha)
                        : '${fechaTexto(s.fecha)}\n${s.descripcion}',
                  ),
                  isThreeLine: s.descripcion.isNotEmpty,
                  trailing: perfil.esFacilitador
                      ? PopupMenuButton<String>(
                          onSelected: (opcion) {
                            if (opcion == 'editar') _abrirFormulario(context, s);
                            if (opcion == 'borrar') _borrar(context, s);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'editar', child: Text('Editar')),
                            PopupMenuItem(value: 'borrar', child: Text('Borrar')),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
