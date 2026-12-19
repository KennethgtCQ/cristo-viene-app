import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../core/widgets/lista_paginada.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';

class BoletinScreen extends StatelessWidget {
  const BoletinScreen({super.key});

  static const _margen = 20.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final repo = context.read<ContenidoRepository>();
    final fecha = DateFormat.yMMMd(Localizations.localeOf(context).toString());

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              children: [
                SizedBox(
                  height: 64 + AppSizes.margenSuperiorBarra,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(68, 0, 68, 12),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Text(
                              l10n.accesoBoletin,
                              style: t.titulo,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 16,
                        bottom: 2,
                        child: AppBotonAtras(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/inicio');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListaPaginada<Publicacion>(
                    cargaDePantalla: true,
                    porScroll: true,
                    primera: repo.paginaBoletin,
                    id: (p) => p.id,
                    builder: (context, todas, pie) {
                      if (todas.isEmpty) {
                        return Center(
                          child: Text(l10n.sinContenido, style: t.descripcion),
                        );
                      }
                      final seleccion = todas
                          .where((p) => p.destacada)
                          .toList();
                      final destacadas = seleccion.isEmpty
                          ? todas.take(2).toList()
                          : seleccion;
                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 32),
                        itemCount: todas.length + 3,
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final ancho = constraints.maxWidth - _margen;
                                final tarjeta = (ancho - 60).clamp(0.0, 520.0);
                                final fraccion = ancho > 0
                                    ? ((tarjeta + 14) / ancho).clamp(.1, 1.0)
                                    : 1.0;
                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: _margen,
                                  ),
                                  child: _Carrusel(
                                    key: ValueKey(fraccion),
                                    fraccion: fraccion,
                                    destacadas: destacadas,
                                    fecha: fecha,
                                  ),
                                );
                              },
                            );
                          }
                          if (i == 1) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(
                                _margen,
                                22,
                                _margen,
                                12,
                              ),
                              child: Text(l10n.loMasReciente, style: t.campo),
                            );
                          }
                          final indice = i - 2;
                          if (indice == todas.length) return pie;
                          final p = todas[indice];
                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              _margen,
                              0,
                              _margen,
                              indice == todas.length - 1 ? 0 : 12,
                            ),
                            child: _Reciente(
                              publicacion: p,
                              fecha: fecha.format(p.fecha),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Carrusel extends StatefulWidget {
  const _Carrusel({
    super.key,
    required this.fraccion,
    required this.destacadas,
    required this.fecha,
  });

  final double fraccion;
  final List<Publicacion> destacadas;
  final DateFormat fecha;

  @override
  State<_Carrusel> createState() => _CarruselState();
}

class _CarruselState extends State<_Carrusel> {
  late final controlador = PageController(viewportFraction: widget.fraccion);

  @override
  void dispose() {
    controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 314,
    child: PageView.builder(
      controller: controlador,
      padEnds: false,
      itemCount: widget.destacadas.length,
      itemBuilder: (context, i) {
        final p = widget.destacadas[i];
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 14, bottom: 4),
          child: _Destacada(
            publicacion: p,
            fecha: widget.fecha.format(p.fecha),
          ),
        );
      },
    ),
  );
}

class _Destacada extends StatelessWidget {
  const _Destacada({required this.publicacion, required this.fecha});

  final Publicacion publicacion;
  final String fecha;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final meta = t.textoBienvenida.copyWith(color: Colors.white, fontSize: 11);
    return AppCard(
      onTap: () => context.push('/boletin/${publicacion.id}'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImagen(url: publicacion.imagenUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x55000000),
                  Colors.transparent,
                  Color(0xC7000000),
                ],
                stops: [0, .35, 1],
              ),
            ),
          ),
          Positioned(
            top: 18,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    publicacion.categoria.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta.copyWith(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(fecha, style: meta, textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    publicacion.titulo,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: t.campo.copyWith(
                      color: Colors.white,
                      fontSize: 19,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const AppIcon(
                  AppIcons.flechaDerecha,
                  size: 26,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Reciente extends StatelessWidget {
  const _Reciente({required this.publicacion, required this.fecha});

  final Publicacion publicacion;
  final String fecha;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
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
