import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../services/firestore_service.dart';
import 'galeria_screen.dart';
import 'inicio_screen.dart';
import 'perfil_screen.dart';
import 'sesiones_screen.dart';

/// Contenedor con la barra de navegación inferior.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.usuario});

  final User usuario;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  void _irA(int indice) => setState(() => _indice = indice);

  @override
  Widget build(BuildContext context) {
    final uid = widget.usuario.uid;
    return StreamBuilder<Perfil>(
      stream: FirestoreService.instance.perfil(
        uid,
        nombrePorDefecto: widget.usuario.displayName ?? 'Participante',
      ),
      builder: (context, snapshot) {
        final perfil = snapshot.data ??
            Perfil(
              nombre: widget.usuario.displayName ?? 'Participante',
              rol: 'participante',
            );
        final pantallas = [
          InicioScreen(uid: uid, perfil: perfil, irA: _irA),
          SesionesScreen(uid: uid, perfil: perfil),
          GaleriaScreen(uid: uid, perfil: perfil),
          PerfilScreen(usuario: widget.usuario, perfil: perfil),
        ];
        return Scaffold(
          body: IndexedStack(index: _indice, children: pantallas),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _indice,
            onDestinationSelected: _irA,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Sesiones',
              ),
              NavigationDestination(
                icon: Icon(Icons.photo_library_outlined),
                selectedIcon: Icon(Icons.photo_library),
                label: 'Galería',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
          ),
        );
      },
    );
  }
}
