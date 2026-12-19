import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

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
        child: CachedNetworkImage(
          imageUrl: foto,
          fit: BoxFit.cover,
          placeholder: (_, _) => alternativa,
          errorWidget: (_, _, _) => alternativa,
        ),
      ),
    );
  }
}
