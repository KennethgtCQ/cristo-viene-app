import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_carga.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../core/widgets/foto_autor.dart';
import '../../../core/widgets/interacciones_contenido.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';

class PublicacionDetalleScreen extends StatefulWidget {
  const PublicacionDetalleScreen({super.key, required this.id});

  final String id;

  @override
  State<PublicacionDetalleScreen> createState() =>
      _PublicacionDetalleScreenState();
}

class _PublicacionDetalleScreenState extends State<PublicacionDetalleScreen> {
  late Future<Publicacion?> _publicacion = _cargar();

  Future<Publicacion?> _cargar() =>
      context.read<ContenidoRepository>().publicacion(widget.id);

  @override
  void didUpdateWidget(covariant PublicacionDetalleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _publicacion = _cargar();
  }

  void _volver() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/boletin');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    final barra = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: t.fondo,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: FutureBuilder<Publicacion?>(
            future: _publicacion,
            builder: (context, snap) {
              final p = snap.data;
              final cargando = snap.connectionState != ConnectionState.done;
              return Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (cargando)
                          const Center(child: AppCarga.pantalla())
                        else if (snap.hasError)
                          Center(
                            child: TextButton(
                              onPressed: () => setState(() {
                                _publicacion = _cargar();
                              }),
                              child: Text(l10n.reintentar),
                            ),
                          )
                        else if (p == null)
                          Center(child: Text(l10n.sinContenido))
                        else
                          ListView(
                            key: ValueKey(p.id),
                            padding: EdgeInsets.zero,
                            children: [
                              _Portada(url: p.imagenUrl),
                              _Articulo(publicacion: p),
                            ],
                          ),
                        PositionedDirectional(
                          start: 14,
                          top: barra + 8,
                          child: Material(
                            color: !cargando && p != null
                                ? const Color(0x59000000)
                                : Colors.transparent,
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: _volver,
                              icon: RotatedBox(
                                quarterTurns: 2,
                                child: AppIcon(
                                  AppIcons.flechaDerecha,
                                  size: 26,
                                  color: !cargando && p != null
                                      ? Colors.white
                                      : t.principal,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!cargando && p != null) _BarraAcciones(publicacion: p),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Portada extends StatelessWidget {
  const _Portada({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(
      bottom: Radius.circular(AppSizes.radio),
    ),
    child: SizedBox(
      height: 345,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImagen(url: url),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x59000000), Colors.transparent],
                stops: [0, .4],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Articulo extends StatelessWidget {
  const _Articulo({required this.publicacion});

  final Publicacion publicacion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = publicacion;
    final locale = Localizations.localeOf(context).toString();
    final fecha = DateFormat.yMMMd(locale).format(p.fecha);
    final hora = TimeOfDay.fromDateTime(p.fecha).format(context);
    final iniciales = p.autor
        .trim()
        .split(RegExp(r'\s+'))
        .where((palabra) => palabra.isNotEmpty)
        .take(2)
        .map((palabra) => palabra.characters.first.toUpperCase())
        .join();
    final parrafos = p.cuerpo.trim().split(RegExp(r'\r?\n[ \t]*\r?\n+'));
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.autor.trim().isNotEmpty) ...[
            Row(
              children: [
                FotoAutor(
                  url: p.autorFotoUrl,
                  tamano: 36,
                  alternativa: CircleAvatar(
                    radius: 18,
                    backgroundColor: t.esOscuro
                        ? t.tabNoSeleccionada
                        : const Color(0xFFE0E0E0),
                    child: Text(
                      iniciales,
                      style: t.cardTitulo.copyWith(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.autor,
                    style: t.cardDetalle.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
          ],
          if (p.categoria.trim().isNotEmpty) ...[
            Text(
              p.categoria.toUpperCase(),
              style: t.campo.copyWith(
                fontSize: 12,
                letterSpacing: 3,
                color: t.terciario,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(p.titulo, style: t.campo.copyWith(fontSize: 20, height: 1.3)),
          const SizedBox(height: 8),
          Text(
            '$fecha · $hora',
            style: t.textoBienvenida.copyWith(fontSize: 11, color: t.terciario),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: t.divisor),
          const SizedBox(height: 16),
          for (var i = 0; i < parrafos.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            Text(
              parrafos[i].trim(),
              style: t.campo.copyWith(
                fontWeight: FontWeight.w300,
                height: 1.45,
              ),
            ),
          ],
          if (p.imagenAdicional.trim().isNotEmpty) ...[
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radio),
              child: SizedBox(
                width: double.infinity,
                height: 200,
                child: AppImagen(url: p.imagenAdicional),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarraAcciones extends StatelessWidget {
  const _BarraAcciones({required this.publicacion});

  final Publicacion publicacion;

  Future<void> _compartir(BuildContext context, bool ingles) async {
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${publicacion.titulo}\n\n${publicacion.cuerpo}',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ingles ? 'Unable to share' : 'No se pudo compartir'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ingles = Localizations.localeOf(context).languageCode == 'en';
    final p = publicacion;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.fondo,
        border: Border(top: BorderSide(color: t.divisor)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InteraccionesContenido(
                    key: ValueKey(p.id),
                    coleccion: 'boletin',
                    id: p.id,
                    compacto: true,
                    reacciones: p.meGustas,
                    comentarios: p.comentarios,
                  ),
                ),
              ),
              Builder(
                builder: (context) => IconButton(
                  tooltip: ingles ? 'Share' : 'Compartir',
                  onPressed: () => _compartir(context, ingles),
                  icon: AppIcon(AppIcons.enviar, size: 24, color: t.principal),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
