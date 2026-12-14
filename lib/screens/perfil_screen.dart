import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// P9 · Perfil: datos del usuario y cierre de sesión.
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.usuario, required this.perfil});

  final User usuario;
  final Perfil perfil;

  Future<void> _salir(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de ModLab?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmar == true) await AuthService.instance.salir();
  }

  @override
  Widget build(BuildContext context) {
    final inicial = perfil.nombre.isEmpty ? 'P' : perfil.nombre[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: ambar,
              foregroundColor: verdeOscuro,
              child: Text(
                inicial,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            perfil.nombre,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(usuario.email ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              label: Text(perfil.esFacilitador ? 'Facilitador' : 'Participante'),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _salir(context),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
