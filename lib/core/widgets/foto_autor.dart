import 'package:flutter/material.dart';

import 'app_imagen.dart';

class FotoAutor extends StatelessWidget {
  const FotoAutor({
    super.key,
    required this.url,
    required this.tamano,
    required this.alternativa,
  });

  final String url;
  final double tamano;
  final Widget alternativa;

  @override
  Widget build(BuildContext context) {
    final foto = url.trim();
    if (foto.isEmpty) return alternativa;
    return SizedBox.square(
      dimension: tamano,
      child: ClipOval(
        child: AppImagen(
          url: foto,
          mientrasCarga: alternativa,
          alternativa: alternativa,
        ),
      ),
    );
  }
}
