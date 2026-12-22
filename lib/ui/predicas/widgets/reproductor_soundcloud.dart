import '../../../core/widgets/app_carga.dart';
import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/models/contenido.dart';
import '../../../data/services/audio_predicas.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon.dart';

class ReproductorSoundCloud extends StatefulWidget {
  const ReproductorSoundCloud({
    super.key,
    required this.audio,
    required this.predica,
  });
  final AudioPlayer audio;
  final Predica predica;
  @override
  State<ReproductorSoundCloud> createState() => _ReproductorSoundCloudState();
}

class _ReproductorSoundCloudState extends State<ReproductorSoundCloud> {
  static const velocidades = [1.0, 1.25, 1.5, 2.0];
  int velocidad = 0;
  bool cargando = false, fallo = false;
  double? buscando;
  late final StreamSubscription<PlayerException> errores;
  AudioPlayer get audio => widget.audio;

  @override
  void initState() {
    super.initState();
    final indice = velocidades.indexOf(audio.speed);
    if (indice >= 0) velocidad = indice;
    errores = audio.errorStream.listen((_) => _error());
  }

  @override
  void dispose() {
    errores.cancel();
    super.dispose();
  }

  void _error() {
    if (!mounted) return;
    setState(() => fallo = true);
    unawaited(audio.stop());
  }

  Future<void> _alternar() async {
    if (cargando) return;
    try {
      if (audio.playing &&
          audio.processingState != ProcessingState.completed &&
          !fallo) {
        await audio.pause();
        return;
      }
      if (fallo || audio.processingState == ProcessingState.idle) {
        final inicio = audio.position;
        setState(() {
          cargando = true;
          fallo = false;
        });
        final respuesta = await FirebaseFunctions.instance
            .httpsCallable(
              'audioPredicaSoundCloud',
              options: HttpsCallableOptions(
                timeout: const Duration(seconds: 125),
              ),
            )
            .call<Map<String, dynamic>>({'id': widget.predica.id});
        if (!mounted) return;
        await AudioPredicas.instancia?.configurarSesion();
        if (!mounted) return;
        final url = Uri.parse(respuesta.data['url'] as String);
        await audio
            .setAudioSource(HlsAudioSource(url), initialPosition: inicio)
            .timeout(const Duration(seconds: 30));
        if (!mounted || fallo) return;
        await audio.setSpeed(velocidades[velocidad]);
        if (!mounted) return;
        SesionPredica.activar(audio, widget.predica);
      } else if (audio.processingState == ProcessingState.completed) {
        await audio.seek(Duration.zero);
      }
      if (!mounted) return;
      setState(() => cargando = false);
      await audio.play();
    } catch (_) {
      _error();
    } finally {
      if (mounted && cargando) setState(() => cargando = false);
    }
  }

  Future<void> _mover(double segundos) async {
    final duracion = audio.duration;
    if (duracion == null) return;
    try {
      await audio.seek(
        Duration(
          milliseconds: (segundos * 1000).round().clamp(
            0,
            duracion.inMilliseconds,
          ),
        ),
      );
    } catch (_) {
      _error();
    } finally {
      if (mounted) setState(() => buscando = null);
    }
  }

  String _tiempo(double segundos) {
    final d = Duration(seconds: segundos.floor());
    String dos(int n) => n.toString().padLeft(2, '0');
    final minutos = d.inHours > 0
        ? '${d.inHours}:${dos(d.inMinutes % 60)}'
        : '${d.inMinutes}';
    return '$minutos:${dos(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ingles = Localizations.localeOf(context).languageCode == 'en';
    final fondo = t.esOscuro
        ? const Color(0xff1c1c1c)
        : const Color(0xfff1f1f1);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: StreamBuilder<PlayerState>(
        stream: audio.playerStateStream,
        builder: (context, estado) {
          final proceso = estado.data?.processingState;
          final activo =
              estado.data?.playing == true &&
              proceso != ProcessingState.completed &&
              !fallo;
          final ocupado = cargando || proceso == ProcessingState.loading;
          return StreamBuilder<Duration?>(
            stream: audio.durationStream,
            builder: (_, duracion) {
              final total = (duracion.data?.inMilliseconds ?? 0) / 1000;
              final listo = total > 0 && !fallo && !ocupado;
              return StreamBuilder<Duration>(
                stream: audio.positionStream,
                builder: (_, avance) {
                  final posicion =
                      (buscando ?? (avance.data?.inMilliseconds ?? 0) / 1000)
                          .clamp(0.0, total);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 6,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 9,
                            disabledThumbRadius: 9,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 13,
                          ),
                          disabledThumbColor: t.acento,
                          disabledInactiveTrackColor: t.principal.withAlpha(40),
                        ),
                        child: Slider(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 9,
                          ),
                          value: posicion,
                          max: total > 0 ? total : 1,
                          activeColor: t.acento,
                          inactiveColor: t.principal.withAlpha(40),
                          onChanged: listo
                              ? (v) => setState(() => buscando = v)
                              : null,
                          onChangeEnd: listo ? _mover : null,
                          semanticFormatterCallback: _tiempo,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_tiempo(posicion), style: t.cardDetalle),
                          Text(
                            total > 0
                                ? '-${_tiempo(total - posicion)}'
                                : '--:--',
                            style: t.cardDetalle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: IconButton(
                              tooltip: ingles
                                  ? 'Back 10 seconds'
                                  : 'Retroceder 10 segundos',
                              onPressed: listo
                                  ? () => _mover(posicion - 10)
                                  : null,
                              icon: AppIcon(
                                AppIcons.retroceder10,
                                size: 34,
                                color: listo ? t.principal : t.secundario,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.acento,
                              boxShadow: [
                                BoxShadow(
                                  color: t.acento.withAlpha(65),
                                  blurRadius: 28,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: IconButton(
                              tooltip: activo
                                  ? (ingles ? 'Pause' : 'Pausar')
                                  : (ingles ? 'Play' : 'Reproducir'),
                              constraints: const BoxConstraints.tightFor(
                                width: 80,
                                height: 80,
                              ),
                              onPressed: ocupado ? null : _alternar,
                              icon: ocupado
                                  ? AppCarga(tamano: 36, sobreFondoOscuro: t.sobreAcento == Colors.white)
                                  : activo
                                  ? AppIcon(
                                      AppIcons.pausa,
                                      color: t.sobreAcento,
                                      size: 24,
                                    )
                                  : AppIcon(
                                      AppIcons.playPredica,
                                      size: 21,
                                      color: t.sobreAcento,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            child: IconButton(
                              tooltip: ingles
                                  ? 'Forward 10 seconds'
                                  : 'Adelantar 10 segundos',
                              onPressed: listo
                                  ? () => _mover(posicion + 10)
                                  : null,
                              icon: AppIcon(
                                AppIcons.adelantar10,
                                size: 34,
                                color: listo ? t.principal : t.secundario,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: t.esOscuro
                              ? const Color(0xff262626)
                              : const Color(0xffe3e3e3),
                          foregroundColor: t.principal,
                        ),
                        onPressed: ocupado
                            ? null
                            : () async {
                                final siguiente =
                                    (velocidad + 1) % velocidades.length;
                                try {
                                  if (listo) {
                                    await audio.setSpeed(
                                      velocidades[siguiente],
                                    );
                                  }
                                  if (mounted) {
                                    setState(() => velocidad = siguiente);
                                  }
                                } catch (_) {
                                  _error();
                                }
                              },
                        child: Text(
                          '${velocidades[velocidad].toString().replaceFirst(".0", "")}×',
                        ),
                      ),
                      if (proceso == ProcessingState.buffering && !fallo)
                        const AppCarga(tamano: 28),
                      if (fallo)
                        Text(
                          ingles ? 'Audio unavailable. Tap play to retry.' : 'No se pudo cargar el audio. Pulsa reproducir para reintentar.',
                          textAlign: TextAlign.center,
                        ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
