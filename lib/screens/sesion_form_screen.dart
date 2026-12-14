import 'package:flutter/material.dart';

import '../models/sesion.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/formato.dart';
import '../utils/validadores.dart';

/// Formulario para crear (Create) o editar (Update) una sesión.
class SesionFormScreen extends StatefulWidget {
  const SesionFormScreen({super.key, required this.uid, this.sesion});

  final String uid;
  final Sesion? sesion;

  @override
  State<SesionFormScreen> createState() => _SesionFormScreenState();
}

class _SesionFormScreenState extends State<SesionFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _descripcion;
  late final TextEditingController _enlace;
  late DateTime _fecha;
  bool _guardando = false;

  bool get _esEdicion => widget.sesion != null;

  @override
  void initState() {
    super.initState();
    final s = widget.sesion;
    _titulo = TextEditingController(text: s?.titulo ?? '');
    _descripcion = TextEditingController(text: s?.descripcion ?? '');
    _enlace = TextEditingController(text: s?.enlace ?? '');
    final manana = DateTime.now().add(const Duration(days: 1));
    _fecha = s?.fecha ?? DateTime(manana.year, manana.month, manana.day, 19);
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    _enlace.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final dia = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (dia == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fecha),
    );
    if (hora == null || !mounted) return;
    setState(() {
      _fecha = DateTime(dia.year, dia.month, dia.day, hora.hour, hora.minute);
    });
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final sesion = Sesion(
      id: widget.sesion?.id ?? '',
      titulo: _titulo.text.trim(),
      descripcion: _descripcion.text.trim(),
      fecha: _fecha,
      enlace: _enlace.text.trim(),
    );
    try {
      final db = FirestoreService.instance;
      if (_esEdicion) {
        await db.actualizarSesion(sesion, widget.uid);
      } else {
        await db.crearSesion(sesion, widget.uid);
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
      appBar: AppBar(title: Text(_esEdicion ? 'Editar sesión' : 'Nueva sesión')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título'),
              maxLength: 80,
              validator: (v) =>
                  Validadores.texto(v, campo: 'El título', min: 3, max: 80),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descripcion,
              decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
              maxLines: 3,
              maxLength: 500,
              validator: (v) =>
                  Validadores.texto(v, campo: 'La descripción', min: 0, max: 500),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _enlace,
              decoration: const InputDecoration(
                labelText: 'Enlace de Discord (opcional)',
                hintText: 'https://discord.gg/...',
              ),
              keyboardType: TextInputType.url,
              validator: Validadores.enlaceDiscord,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('Fecha y hora'),
                subtitle: Text(fechaTexto(_fecha)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _elegirFecha,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_guardando ? 'Guardando…' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
