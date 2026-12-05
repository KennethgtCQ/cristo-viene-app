import 'package:flutter/material.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_imagen.dart';

/// Avatar circular con borde del acento. Muestra inicial si no hay foto.
class AvatarPerfil extends StatelessWidget {
  const AvatarPerfil({
    super.key,
    required this.nombre,
    required this.fotoUrl,
    this.radio = 44,
    this.mostrarBorde = true,
  });

  final String nombre;
  final String fotoUrl;
  final double radio;
  final bool mostrarBorde;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : '';
    return Container(
      width: radio * 2,
      height: radio * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: mostrarBorde ? Border.all(color: t.acento, width: 2) : null,
      ),
      child: ClipOval(
        child: fotoUrl.isNotEmpty
            ? AppImagen(url: fotoUrl)
            : ColoredBox(
                color: t.campoFondo,
                child: Center(
                  child: Text(
                    inicial,
                    style: t.titulo.copyWith(fontSize: radio * 0.7),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Avatar con botón de edición superpuesto (lápiz).
class AvatarPerfilEditable extends StatelessWidget {
  const AvatarPerfilEditable({
    super.key,
    required this.nombre,
    required this.fotoUrl,
    required this.onTap,
  });

  final String nombre;
  final String fotoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Stack(
      children: [
        AvatarPerfil(nombre: nombre, fotoUrl: fotoUrl, radio: 50),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: t.acento,
                shape: BoxShape.circle,
                border: Border.all(color: t.fondo, width: 2),
              ),
              child: AppIcon(AppIcons.editarPerfil, size: 16, color: t.sobreAcento),
            ),
          ),
        ),
      ],
    );
  }
}
