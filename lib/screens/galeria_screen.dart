import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../models/proyecto.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import 'proyecto_form_screen.dart';

/// P7 · Galería: cualquier usuario publica (Create) y ve (Read) proyectos;
/// solo el autor edita (Update); el autor o el facilitador borran (Delete).
class GaleriaScreen extends StatelessWidget {
  const GaleriaScreen({super.key, required this.uid, required this.perfil});

  final String uid;
  final Perfil perfil;

  Future<void> _abrirFormulario(BuildContext context, [Proyecto? proyecto]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProyectoFormScreen(
          uid: uid,
          autorNombre: perfil.nombre,
          proyecto: proyecto,
        ),
      ),
    );
  }

  Future<void> _borrar(BuildContext context, Proyecto p) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar proyecto'),
        content: Text('¿Seguro que quieres borrar "${p.titulo}"?'),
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
      await FirestoreService.instance.borrarProyecto(p.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Proyecto borrado')));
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
      appBar: AppBar(title: const Text('Galería')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        tooltip: 'Subir proyecto',
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Proyecto>>(
        stream: FirestoreService.instance.proyectos(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(AuthService.mensajeDeError(snapshot.error!)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final proyectos = snapshot.data!;
          if (proyectos.isEmpty) {
            return const Center(
              child: Text('Todavía no hay proyectos. ¡Sube el primero!'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: proyectos.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final p = proyectos[i];
              final esMio = p.autorId == uid;
              final puedeBorrar = esMio || perfil.esFacilitador;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: esMio ? ambar : verdeModLab,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.extension),
                  ),
                  title: Text(p.titulo),
                  subtitle: Text(
                    '${p.modulo} · ${p.autorNombre}'
                    '${p.descripcion.isEmpty ? '' : '\n${p.descripcion}'}',
                  ),
                  isThreeLine: p.descripcion.isNotEmpty,
                  trailing: puedeBorrar
                      ? PopupMenuButton<String>(
                          onSelected: (opcion) {
                            if (opcion == 'editar') _abrirFormulario(context, p);
                            if (opcion == 'borrar') _borrar(context, p);
                          },
                          itemBuilder: (_) => [
                            if (esMio)
                              const PopupMenuItem(
                                  value: 'editar', child: Text('Editar')),
                            const PopupMenuItem(
                                value: 'borrar', child: Text('Borrar')),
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
