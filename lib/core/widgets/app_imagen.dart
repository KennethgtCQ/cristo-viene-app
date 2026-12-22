import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_carga.dart';
import 'app_icon.dart';
import 'esqueleto.dart';

/// Imagen de red con esqueleto de carga y fondo neutro si falla.
class AppImagen extends StatelessWidget {
  const AppImagen({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alternativa,
    this.mientrasCarga,
  });

  final String url;
  final BoxFit fit;
  final Widget? alternativa;
  final Widget? mientrasCarga;

  @override
  Widget build(BuildContext context) {
    final relleno = alternativa ?? ColoredBox(color: context.tokens.campoFondo);
    final foto = url.trim();
    if (foto.isEmpty) return relleno;
    final error =
        alternativa ??
        ColoredBox(
          color: context.tokens.campoFondo,
          child: Center(
            child: AppIcon(
              AppIcons.galeria,
              size: 20,
              color: context.tokens.secundario,
            ),
          ),
        );
    if (kIsWeb) {
      final host = Uri.tryParse(foto)?.host;
      // Las URLs de descarga de Storage pueden carecer de CORS aunque
      // el navegador pueda mostrar la imagen directamente.
      final esStorage =
          host == 'firebasestorage.googleapis.com' ||
          host == 'storage.googleapis.com' ||
          (host?.endsWith('.storage.googleapis.com') ?? false);
      return Image.network(
        foto,
        fit: fit,
        webHtmlElementStrategy: esStorage
            ? WebHtmlElementStrategy.prefer
            : WebHtmlElementStrategy.fallback,
        frameBuilder: mientrasCarga == null
            ? AppCarga.imagen
            : (_, child, frame, inmediata) =>
                  inmediata || frame != null ? child : mientrasCarga!,
        errorBuilder: (_, _, _) => error,
      );
    }
    return CachedNetworkImage(
      imageUrl: foto,
      fit: fit,
      placeholder: (_, _) => mientrasCarga ?? const EsqueletoImagen(),
      errorWidget: (_, _, _) => error,
    );
  }
}
