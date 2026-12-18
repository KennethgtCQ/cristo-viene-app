import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.ancho = anchoPredeterminado,
    this.sobreFondoOscuro,
  });

  static const double anchoPredeterminado = 116;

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
