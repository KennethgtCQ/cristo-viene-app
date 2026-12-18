import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../view_models/auth_view_model.dart';
import '../../../core/widgets/app_carga.dart';

/// Se muestra mientras se resuelve si hay una sesión abierta.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      body: Center(
        child: auth.perfilNoDisponible
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo cargar tu perfil.'),
                  TextButton(
                    onPressed: auth.reintentarSesion,
                    child: const Text('Reintentar'),
                  ),
                  TextButton(
                    onPressed: () => context.go('/biblia'),
                    child: const Text('Leer la Biblia'),
                  ),
                ],
              )
            : const AppCarga.pantalla(),
      ),
    );
  }
}
