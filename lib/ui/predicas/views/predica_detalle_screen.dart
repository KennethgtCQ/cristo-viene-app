import '../../../core/widgets/app_carga.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/contenido.dart';
import '../../../data/services/audio_predicas.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/reproductor_soundcloud.dart';

class PredicaDetalleScreen extends StatefulWidget {
  const PredicaDetalleScreen({super.key, required this.predica});
  final Predica predica;

  @override
  State<PredicaDetalleScreen> createState() => _PredicaDetalleScreenState();
}

class _PredicaDetalleScreenState extends State<PredicaDetalleScreen> {
  final audio = AudioPlayer();
  @override
  void dispose() {
    AudioPredicas.instancia?.desconectar(audio);
    audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final predica = widget.predica;
    final tema = context.tokens;
    final ingles = Localizations.localeOf(context).languageCode == 'en';
    final fondo = tema.esOscuro ? const Color(0xff121212) : Colors.white;
    final enlace = Uri.parse(predica.permalink);
    final textos = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: fondo,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(fondo, tema.acento, .24)!, fondo],
            stops: const [0, .55],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                          child: _Cabecera(predica: predica, ingles: ingles),
                        ),
                        const SizedBox(height: 20),
                        Stack(
                          children: [
                            _Portada(url: predica.imagenUrl),
                            Positioned(
                              left: 46,
                              bottom: 14,
                              child: StreamBuilder<PlayerState>(
                                stream: audio.playerStateStream,
                                builder: (_, s) => _Ecualizador(
                                  activo:
                                      s.data?.playing == true &&
                                      s.data?.processingState ==
                                          ProcessingState.ready,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (predica.serie.isNotEmpty)
                                  Text(
                                    '${ingles ? "Series" : "Serie"}: ${predica.serie}',
                                    style: tema.campo.copyWith(
                                      color: tema.acento,
                                      fontSize: 13,
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  predica.titulo,
                                  style: tema.titulo.copyWith(
                                    fontSize: 23,
                                    height: 1.2,
                                  ),
                                ),
                                if (predica.autor.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    predica.autor,
                                    style: tema.descripcion.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ReproductorSoundCloud(predica: predica, audio: audio),
                        TextButton(
                          onPressed: () async {
                            try {
                              if (await launchUrl(
                                enlace,
                                mode: LaunchMode.externalApplication,
                              )) {
                                return;
                              }
                            } catch (_) {
                              // El dispositivo puede carecer de una aplicación compatible.
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(textos.predicaErrorSoundCloud),
                                ),
                              );
                            }
                          },
                          child: Text(
                            textos.predicaFuenteSoundCloud,
                            style: tema.cardDetalle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.predica, required this.ingles});
  final Predica predica;
  final bool ingles;
  @override
  Widget build(BuildContext context) {
    final tema = context.tokens;
    return Row(
      children: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: RotatedBox(
            quarterTurns: 1,
            child: AppIcon(
              AppIcons.flechaDerecha,
              size: 16,
              color: tema.principal,
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                ingles ? 'Now playing' : 'Reproduciendo',
                style: tema.cardDetalle,
              ),
              Text(
                ingles ? 'Messages' : 'Mensajes',
                style: tema.cardTitulo.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        Builder(
          builder: (ctx) => IconButton(
            tooltip: ingles ? 'Share' : 'Compartir',
            onPressed: () async {
              final box = ctx.findRenderObject() as RenderBox;
              try {
                await SharePlus.instance.share(
                  ShareParams(
                    text: '${predica.titulo}\n${predica.permalink}',
                    sharePositionOrigin:
                        box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        ingles ? 'Unable to share' : 'No se pudo compartir',
                      ),
                    ),
                  );
                }
              }
            },
            icon: AppIcon(AppIcons.enviar, size: 20, color: tema.principal),
          ),
        ),
      ],
    );
  }
}

class _Portada extends StatelessWidget {
  const _Portada({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) {
    final tema = context.tokens;
    final lado = math.min(320.0, MediaQuery.sizeOf(context).height * .34);
    final base = tema.esOscuro
        ? const Color(0xff262626)
        : const Color(0xffe3e3e3);
    final alternativa = Center(
      child: Image.asset(
        tema.esOscuro
            ? 'assets/images/logo_negro.png'
            : 'assets/images/logo_blanco.png',
        width: lado * .38,
        opacity: const AlwaysStoppedAnimation(.45),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lado),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(base, tema.acento, .6)!, base],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 50,
                  offset: Offset(0, 20),
                ),
              ],
            ),
            child: url.isEmpty
                ? alternativa
                : Image.network(
                    url.replaceFirst('-large.', '-t500x500.'),
                    frameBuilder: AppCarga.imagen,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _portadaOriginal(alternativa),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _portadaOriginal(Widget logo) =>
      Image.network(
        url,
        fit: BoxFit.cover,
        frameBuilder: AppCarga.imagen,
        errorBuilder: (_, _, _) => logo,
      );
}

class _Ecualizador extends StatefulWidget {
  const _Ecualizador({required this.activo});
  final bool activo;
  @override
  State<_Ecualizador> createState() => _EcualizadorState();
}

class _EcualizadorState extends State<_Ecualizador>
    with SingleTickerProviderStateMixin {
  late final animacion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  @override
  void initState() {
    super.initState();
    if (widget.activo) animacion.repeat();
  }

  @override
  void didUpdateWidget(_Ecualizador oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activo == widget.activo) return;
    if (widget.activo) {
      animacion.repeat();
    } else {
      animacion.reset();
    }
  }

  @override
  void dispose() {
    animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 34,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(12),
    ),
    child: AnimatedBuilder(
      animation: animacion,
      builder: (_, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final fase in [0, .2, .4, .1])
            Container(
              width: 4,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              height: widget.activo
                  ? 11 - 7 * math.cos((animacion.value + fase) * 2 * math.pi)
                  : 4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    ),
  );
}
