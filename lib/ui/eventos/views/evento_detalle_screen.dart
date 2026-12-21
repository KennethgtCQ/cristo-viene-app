import 'membresia_screen.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_carga.dart';
import '../../../data/services/calendario_service.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';

class EventoDetalleScreen extends StatefulWidget {
  const EventoDetalleScreen({super.key, required this.idEvento});

  final String idEvento;

  @override
  State<EventoDetalleScreen> createState() => _EventoDetalleScreenState();
}

class _EventoDetalleScreenState extends State<EventoDetalleScreen> {
  late Future<Evento?> _evento;
  late Future<String?> _asistencia;
  bool _guardando = false;
  bool _abriendoCalendario = false;
  String? _estadoAsistencia;
  int? _contador;

  @override
  void initState() {
    super.initState();
    final repository = context.read<ContenidoRepository>();
    _evento = repository.evento(widget.idEvento);
    _asistencia = repository.estadoAsistenciaEvento(widget.idEvento);
  }

  Future<void> _agregarAlCalendario(Evento evento) async {
    if (_guardando ||
        _abriendoCalendario ||
        _estadoAsistencia != 'confirmado') {
      return;
    }
    setState(() => _abriendoCalendario = true);
    try {
      await CalendarioService.abrir(evento);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorAbrirCalendario),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _abriendoCalendario = false);
    }
  }

  Future<void> _cambiarAsistencia(AppLocalizations l10n, Evento evento) async {
    final anterior = _estadoAsistencia;
    final nuevo = anterior == 'confirmado' ? 'cancelado' : 'confirmado';
    setState(() => _guardando = true);
    try {
      if (evento.membresia && nuevo == 'confirmado') {
        final enviado = await Navigator.of(context, rootNavigator: true)
            .push<bool>(
              MaterialPageRoute(
                builder: (_) => MembresiaScreen(idEvento: evento.id),
              ),
            );
        if (enviado != true) return;
      } else {
        await context.read<ContenidoRepository>().cambiarAsistenciaEvento(
          widget.idEvento,
          nuevo,
        );
      }
      if (!mounted) return;
      setState(() {
        _estadoAsistencia = nuevo;
        _contador =
            (_contador ?? 0) +
            (nuevo == 'confirmado' ? 1 : 0) -
            (anterior == 'confirmado' ? 1 : 0);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nuevo == 'confirmado'
                ? l10n.asistenciaConfirmadaEvento
                : l10n.asistenciaCanceladaEvento,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final estiloBoton = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radio),
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.detalleEvento,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/eventos'),
            ),
            Expanded(
              child: FutureBuilder<Evento?>(
                future: _evento,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text(l10n.errorCargarGestion));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: AppCarga.pantalla());
                  }
                  final evento = snapshot.data;
                  if (evento == null) {
                    return Center(child: Text(l10n.eventoNoDisponible));
                  }
                  _contador ??= evento.contadorAsistentes;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.paddingPantalla,
                      16,
                      AppSizes.paddingPantalla,
                      32,
                    ),
                    children: [
                      if (evento.imagenUrl.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.radio),
                          child: SizedBox(
                            height: 220,
                            child: AppImagen(url: evento.imagenUrl),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      Text(evento.titulo, style: tokens.subtitulo),
                      const SizedBox(height: 12),
                      _DatoEvento(
                        icono: Icons.calendar_month_outlined,
                        texto: [
                          DateFormat.yMMMMEEEEd(
                            Localizations.localeOf(context).toString(),
                          ).format(evento.inicio),
                          '${DateFormat.jm(Localizations.localeOf(context).toString()).format(evento.inicio)} - ${DateFormat.jm(Localizations.localeOf(context).toString()).format(evento.fin)}',
                        ].join(' · '),
                      ),
                      const SizedBox(height: 10),
                      _DatoEvento(
                        icono: Icons.location_on_outlined,
                        texto: evento.lugar,
                      ),
                      const SizedBox(height: 18),
                      if (evento.texto.isNotEmpty)
                        Text(
                          evento.texto,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      const SizedBox(height: 20),
                      FutureBuilder<String?>(
                        future: _asistencia,
                        builder: (context, attendance) {
                          if (attendance.hasError) {
                            return Text(l10n.errorCargarGestion);
                          }
                          if (attendance.connectionState ==
                                  ConnectionState.waiting &&
                              _estadoAsistencia == null) {
                            return const AppCarga();
                          }
                          _estadoAsistencia ??= attendance.data;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.inscritosEvento(_contador ?? 0),
                                style: tokens.cardDetalle,
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  style: estiloBoton,
                                  onPressed: _guardando || _abriendoCalendario
                                      ? null
                                      : () => _cambiarAsistencia(l10n, evento),
                                  child: _guardando
                                      ? const SizedBox.square(
                                          dimension: 20,
                                          child: AppCarga(tamano: 20),
                                        )
                                      : Text(
                                          _estadoAsistencia == 'confirmado'
                                              ? l10n.cancelarInscripcionEvento
                                              : l10n.inscribirmeEvento,
                                        ),
                                ),
                              ),
                              if (_estadoAsistencia == 'confirmado' &&
                                  CalendarioService.disponible) ...[
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  style: estiloBoton,
                                  onPressed: _guardando || _abriendoCalendario
                                      ? null
                                      : () => _agregarAlCalendario(evento),
                                  icon: Builder(
                                    builder: (context) => AppIcon(
                                      AppIcons.calendarioAgregar,
                                      size: 24,
                                      color: IconTheme.of(context).color,
                                    ),
                                  ),
                                  label: Text(l10n.agregarAlCalendario),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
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

class _DatoEvento extends StatelessWidget {
  const _DatoEvento({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icono, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(texto)),
    ],
  );
}
