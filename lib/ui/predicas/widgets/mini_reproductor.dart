import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/services/audio_predicas.dart';
import '../views/predica_detalle_screen.dart';

class ConMiniReproductor extends StatelessWidget {
  const ConMiniReproductor({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      if (MediaQuery.viewInsetsOf(context).bottom == 0)
        Positioned(
          left: 10,
          right: 10,
          bottom: 8,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ValueListenableBuilder<SesionPredica?>(
                valueListenable: SesionPredica.mini,
                builder: (_, sesion, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  reverseDuration: const Duration(milliseconds: 360),
                  transitionBuilder: _transicion,
                  child: sesion == null
                      ? null
                      : _Mini(key: ObjectKey(sesion), sesion: sesion),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  static Widget _transicion(Widget child, Animation<double> animacion) =>
      AnimatedBuilder(
        animation: animacion,
        child: child,
        builder: (_, barra) {
          final salida = animacion.status == AnimationStatus.reverse;
          final t = 1 - animacion.value;
          final distancia = salida
              ? const Cubic(.5, 0, .75, 0).transform((t / .7).clamp(0, 1))
              : 1 - const Cubic(.2, .8, .2, 1).transform(animacion.value);
          return IgnorePointer(
            ignoring: salida,
            child: Opacity(
              opacity: salida ? ((1 - t) / .3).clamp(0, 1) : 1 - distancia,
              child: Transform.translate(
                offset: Offset(0, distancia * 94),
                child: Transform.scale(
                  alignment: Alignment.bottomCenter,
                  scaleX: 1 - distancia * .06,
                  scaleY: 1 - distancia * (salida ? 0.5 : 0.4),
                  child: barra,
                ),
              ),
            ),
          );
        },
      );
}

class _Mini extends StatelessWidget {
  const _Mini({super.key, required this.sesion});
  final SesionPredica sesion;

  Future<void> alternar() async {
    final audio = sesion.audio;
    try {
      if (audio.playing) {
        await audio.pause();
      } else {
        await audio.play();
      }
    } catch (_) {
      sesion.cerrar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = sesion.predica;
    final audio = sesion.audio;
    final ingles = Localizations.localeOf(context).languageCode == 'en';
    final detalle = p.autor.trim().isEmpty ? p.serie : p.autor;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38000000),
            offset: Offset(0, 12),
            blurRadius: 32,
          ),
        ],
      ),
      child: Material(
        color: t.tarjetaFondo,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 11, 6, 11),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () =>
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PredicaDetalleScreen(predica: p),
                            ),
                          ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: SizedBox.square(
                              dimension: 44,
                              child: AppImagen(
                                url: p.imagenUrl,
                                alternativa: Center(
                                  child: AppIcon(
                                    AppIcons.navPredicas,
                                    size: 22,
                                    color: t.secundario,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.titulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.cardTitulo.copyWith(fontSize: 15),
                                ),
                                if (detalle.isNotEmpty)
                                  Text(
                                    detalle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.cardDetalle.copyWith(
                                      fontSize: 12,
                                      color: t.secundario,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  StreamBuilder<PlayerState>(
                    stream: audio.playerStateStream,
                    initialData: audio.playerState,
                    builder: (_, s) {
                      final activo = s.data?.playing ?? false;
                      return IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: t.acento,
                          fixedSize: const Size.square(44),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: alternar,
                        tooltip: activo
                            ? (ingles ? 'Pause' : 'Pausar')
                            : (ingles ? 'Play' : 'Reproducir'),
                        icon: AppIcon(
                          activo ? AppIcons.pausa : AppIcons.playPredica,
                          size: 17,
                          color: t.sobreAcento,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: sesion.cerrar,
                    tooltip: ingles ? 'Close player' : 'Cerrar reproductor',
                    icon: AppIcon(
                      AppIcons.cerrar,
                      size: 16,
                      color: t.secundario,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: StreamBuilder<Duration>(
                stream: audio.positionStream,
                initialData: audio.position,
                builder: (_, s) {
                  final total =
                      audio.duration?.inMilliseconds ?? p.minutos * 60000;
                  return LinearProgressIndicator(
                    minHeight: 3,
                    color: t.acento,
                    backgroundColor: t.campoFondo,
                    value: total <= 0
                        ? 0
                        : ((s.data?.inMilliseconds ?? 0) / total).clamp(0, 1),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
