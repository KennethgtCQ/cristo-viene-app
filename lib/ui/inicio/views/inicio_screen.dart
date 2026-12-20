import '../../../core/widgets/app_carga.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/placeholders.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../perfil/widgets/avatar_perfil.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late var eventos = context.read<ContenidoRepository>().eventosInicio();
  late var noticiasInicio = context
      .read<ContenidoRepository>()
      .noticiasInicio();
  GoRouterDelegate? _navegacion;
  bool _visible = false;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _alReanudar);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final navegacion = GoRouter.maybeOf(context)?.routerDelegate;
    if (identical(navegacion, _navegacion)) return;
    _navegacion?.removeListener(_alNavegar);
    _navegacion = navegacion;
    _visible = navegacion?.state.matchedLocation == '/inicio';
    navegacion?.addListener(_alNavegar);
  }

  @override
  void dispose() {
    _navegacion?.removeListener(_alNavegar);
    _ciclo.dispose();
    super.dispose();
  }

  void _alNavegar() {
    final visible = _navegacion?.state.matchedLocation == '/inicio';
    final regreso = visible && !_visible;
    _visible = visible;
    if (regreso) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _visible) _recargarNoticias();
      });
    }
  }

  void _alReanudar() {
    if (mounted && _visible) _recargarNoticias(actualizar: false);
  }

  Future<void> _recargarNoticias({bool actualizar = true}) async {
    final carga = context.read<ContenidoRepository>().noticiasInicio(
      actualizar: actualizar,
    );
    setState(() {
      noticiasInicio = carga;
    });
    try {
      await carga;
    } catch (_) {
      // FutureBuilder muestra la acción de reintentar.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final repo = context.read<ContenidoRepository>();

    return SafeArea(
      top: false,
      child: RefreshIndicator(
        onRefresh: _recargarNoticias,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const _Portada(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FutureBuilder<List<Evento>>(
                future: eventos,
                builder: (context, snap) {
                  final proximo = snap.data
                      ?.where((e) => e.esProximo)
                      .firstOrNull;
                  if (proximo != null) return _ProximoEvento(evento: proximo);
                  return AppCard(
                    fondo: t.esOscuro ? t.campoFondo : t.tarjetaFondo,
                    child: SizedBox(
                      height: 110,
                      child: Center(
                        child: snap.hasError
                            ? TextButton(
                                onPressed: () {
                                  setState(() {
                                    eventos = repo.eventosInicio();
                                  });
                                },
                                child: Text(l10n.reintentar),
                              )
                            : snap.hasData
                            ? _Vacio(texto: l10n.sinContenido)
                            : const AppCarga(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 26),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.margenBarra),
              child: _AccesosRapidos(),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.noticias, style: t.campo),
                  const SizedBox(height: 12),
                  FutureBuilder<List<Publicacion>>(
                    future: noticiasInicio,
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return TextButton(
                          onPressed: _recargarNoticias,
                          child: Text(l10n.reintentar),
                        );
                      }
                      if (!snap.hasData) return const Center(child: AppCarga());
                      final noticias = snap.data!.take(2).toList();
                      if (noticias.isEmpty) {
                        return _Vacio(texto: l10n.sinContenido);
                      }
                      return Column(
                        children: [
                          for (var i = 0; i < noticias.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _Novedad(publicacion: noticias[i]),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Portada extends StatelessWidget {
  const _Portada();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final usuario = context.watch<AuthViewModel>().usuario;
    final superior = MediaQuery.paddingOf(context).top;
    // La foto se extiende por debajo de la primera mitad de la tarjeta.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(
          bottom: -55,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImagen(url: AppPlaceholders.hero),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x26000000), Color(0xB3000000)],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 265),
          padding: EdgeInsets.only(
            top: superior.clamp(44.0, double.infinity),
            bottom: 17,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 114),
                    child: AppLogo(ancho: 120, sobreFondoOscuro: true),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l.notificacionesTitulo,
                            onPressed: () => context.push('/notificaciones'),
                            icon: const AppIcon(
                              AppIcons.campana,
                              size: 26,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Semantics(
                            button: true,
                            label: l.miPerfil,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => context.go('/mas'),
                              child: AvatarPerfil(
                                radio: 20,
                                nombre: usuario?.nombreCompleto ?? '',
                                fotoUrl: usuario?.fotoUrl ?? '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.unaIglesiaUnaFamilia.replaceFirst(', ', ',\n'),
                      style: t.titulo.copyWith(
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.heroDescripcion,
                      style: t.textoBienvenida.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l.proximoEvento,
                      style: t.campo.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProximoEvento extends StatelessWidget {
  const _ProximoEvento({required this.evento});
  final Evento evento;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = Localizations.localeOf(context).toString();
    final hora = DateFormat.jm(locale);
    final dia = DateFormat.EEEE(locale).format(evento.inicio);
    final mes = DateFormat.MMM(locale)
        .format(evento.inicio)
        .replaceAll('.', '')
        .toUpperCase();
    return AppCard(
      fondo: t.esOscuro ? t.campoFondo : t.tarjetaFondo,
      onTap: () => context.push('/eventos/${evento.id}'),
      padding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 82),
        child: Row(
          children: [
            Container(
              width: 74,
              constraints: const BoxConstraints(minHeight: 81),
              decoration: BoxDecoration(
                color: t.opcionFondo,
                borderRadius: BorderRadius.circular(AppSizes.radio),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      toBeginningOfSentenceCase(dia),
                      style: t.diaProximo.copyWith(color: t.terciario),
                    ),
                  ),
                  Text(
                    '${evento.inicio.day}',
                    style: t.fechaEventos.copyWith(height: 1.1),
                  ),
                  Text(mes, style: t.diaProximo.copyWith(color: t.terciario)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    evento.titulo,
                    style: t.eventoTitulo.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${hora.format(evento.inicio)} - ${hora.format(evento.fin)}',
                    style: t.hora.copyWith(
                      fontWeight: FontWeight.w300,
                      color: t.secundario,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    evento.lugar,
                    style: t.lugar.copyWith(color: t.terciario),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            AppIcon(AppIcons.flechaDerecha, size: 18, color: t.terciario),
          ],
        ),
      ),
    );
  }
}

class _Novedad extends StatelessWidget {
  const _Novedad({required this.publicacion});
  final Publicacion publicacion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fecha = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    return AppCard(
      fondo: t.esOscuro ? t.campoFondo : t.tarjetaFondo,
      onTap: () => context.push('/boletin/${publicacion.id}'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radio),
            child: SizedBox(
              width: 96,
              height: 80,
              child: AppImagen(url: publicacion.imagenUrl),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  publicacion.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.cardTitulo.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
                if (publicacion.resumen.isNotEmpty) ...[
                  const SizedBox(height: 4),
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
                const SizedBox(height: 6),
                Text(
                  fecha.format(publicacion.fecha),
                  style: t.textoBienvenida.copyWith(
                    fontSize: 10,
                    color: t.terciario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          AppIcon(AppIcons.flechaDerecha, size: 18, color: t.terciario),
        ],
      ),
    );
  }
}

class _AccesosRapidos extends StatelessWidget {
  const _AccesosRapidos();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accesos = [
      (AppIcons.biblia, l10n.accesoBiblia, '/biblia'),
      (AppIcons.boletin, l10n.accesoBoletin, '/boletin'),
      (AppIcons.ofrendar, l10n.accesoOfrendar, '/ofrendas'),
      (AppIcons.oraciones, l10n.accesoOraciones, '/oraciones'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < accesos.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _Acceso(
              icono: accesos[i].$1,
              etiqueta: accesos[i].$2,
              ruta: accesos[i].$3,
            ),
          ),
        ],
      ],
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.icono,
    required this.etiqueta,
    required this.ruta,
  });

  final String icono;
  final String etiqueta;
  final String ruta;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radio = BorderRadius.circular(AppSizes.radio);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => context.push(ruta),
          borderRadius: radio,
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 88),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Ink(
                    decoration: BoxDecoration(
                      color: t.opcionFondo,
                      borderRadius: radio,
                    ),
                    child: Center(
                      child: AppIcon(icono, size: 40, color: t.opcionTexto),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(etiqueta, textAlign: TextAlign.center, style: t.opcion),
            ],
          ),
        ),
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(texto, style: context.tokens.descripcion),
  );
}
