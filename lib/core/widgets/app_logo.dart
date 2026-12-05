import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.ancho = 116, this.sobreFondoOscuro});

  final double ancho;
  final bool? sobreFondoOscuro;

  @override
  Widget build(BuildContext context) {
    final blanco = sobreFondoOscuro ?? context.tokens.esOscuro;
    return Image.asset(
      blanco ? 'assets/images/logo_blanco.png' : 'assets/images/logo_negro.png',
      width: ancho,
      semanticLabel: 'Cristo Viene',
    );
  }
}
