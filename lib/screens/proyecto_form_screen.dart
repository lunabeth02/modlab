import 'package:flutter/material.dart';

import '../models/proyecto.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/validadores.dart';

/// P8 · Subir (Create) o editar (Update) un proyecto de la galería.
class ProyectoFormScreen extends StatefulWidget {
  const ProyectoFormScreen({
    super.key,
    required this.uid,
    required this.autorNombre,
    this.proyecto,
  });

  final String uid;
  final String autorNombre;
  final Proyecto? proyecto;

  @override
  State<ProyectoFormScreen> createState() => _ProyectoFormScreenState();
}

class _ProyectoFormScreenState extends State<ProyectoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _descripcion;
  late String _modulo;
  bool _guardando = false;

  bool get _esEdicion => widget.proyecto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.proyecto;
    _titulo = TextEditingController(text: p?.titulo ?? '');
    _descripcion = TextEditingController(text: p?.descripcion ?? '');
    _modulo = (p != null && modulosTaller.contains(p.modulo))
        ? p.modulo
        : modulosTaller.first;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final db = FirestoreService.instance;
      if (_esEdicion) {
        await db.actualizarProyecto(
          widget.proyecto!.id,
          titulo: _titulo.text,
          descripcion: _descripcion.text,
          modulo: _modulo,
        );
      } else {
        await db.crearProyecto(
          titulo: _titulo.text,
          descripcion: _descripcion.text,
          modulo: _modulo,
          autorId: widget.uid,
          autorNombre: widget.autorNombre,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.mensajeDeError(e))),
      );
      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar proyecto' : 'Subir proyecto')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título del proyecto'),
              maxLength: 80,
              validator: (v) =>
                  Validadores.texto(v, campo: 'El título', min: 3, max: 80),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descripcion,
              decoration: const InputDecoration(
                labelText: 'Describe qué hiciste y qué aprendiste',
              ),
              maxLines: 4,
              maxLength: 500,
              validator: (v) =>
                  Validadores.texto(v, campo: 'La descripción', min: 0, max: 500),
            ),
            const SizedBox(height: 8),
            const Text('Módulo relacionado'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in modulosTaller)
                  ChoiceChip(
                    label: Text(m),
                    selected: _modulo == m,
                    onSelected: (_) => setState(() => _modulo = m),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_guardando
                  ? 'Guardando…'
                  : _esEdicion
                      ? 'Guardar cambios'
                      : 'Publicar en la galería'),
            ),
          ],
        ),
      ),
    );
  }
}
