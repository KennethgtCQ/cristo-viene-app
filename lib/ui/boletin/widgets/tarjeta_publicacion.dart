import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/models/contenido.dart';

class TarjetaPublicacion extends StatelessWidget {
  const TarjetaPublicacion({super.key, required this.publicacion});

  final Publicacion publicacion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fecha = DateFormat.yMMMd(Localizations.localeOf(context).toString())
        .format(publicacion.fecha);
    return AppCard(
      fondo: t.esOscuro ? t.campoFondo : t.tarjetaFondo,
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/boletin/${publicacion.id}'),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radio),
              child: SizedBox(
                width: (constraints.maxWidth * .44).clamp(0.0, 130.0),
                height: 100,
                child: AppImagen(url: publicacion.imagenUrl),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fecha,
                    style: t.textoBienvenida.copyWith(
                      fontSize: 10,
                      color: t.terciario,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    publicacion.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.campo.copyWith(fontSize: 12, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    publicacion.resumen,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.textoBienvenida.copyWith(
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            AppIcon(AppIcons.flechaDerecha, size: 18, color: t.terciario),
          ],
        ),
      ),
    );
  }
}
