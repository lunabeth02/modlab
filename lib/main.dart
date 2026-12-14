import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // firebase_options.dart lo genera el comando `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ModLabApp());
}

class ModLabApp extends StatelessWidget {
  const ModLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ModLab',
      debugShowCheckedModeBanner: false,
      theme: temaModLab(),
      // Si hay sesión iniciada se muestra la app; si no, el inicio de sesión.
      home: StreamBuilder<User?>(
        stream: AuthService.instance.cambiosDeSesion,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final usuario = snapshot.data;
          if (usuario == null) return const LoginScreen();
          return HomeShell(usuario: usuario);
        },
      ),
    );
  }
}
