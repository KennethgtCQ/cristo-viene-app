import 'panel_comentarios.dart';
import '../../ui/auth/view_models/auth_view_model.dart';

import 'package:flutter/material.dart';

import 'app_icon.dart';
import '../constants/app_icons.dart';

import 'package:provider/provider.dart';

import '../../data/repositories/contenido_repository.dart';
import '../../l10n/app_localizations.dart';

class InteraccionesContenido extends StatefulWidget {
  const InteraccionesContenido({
    super.key,
    required this.coleccion,
    required this.id,
    required this.reacciones,
    required this.comentarios,
  });
  final String coleccion, id;
  final int reacciones, comentarios;
  @override
  State<InteraccionesContenido> createState() => _InteraccionesContenidoState();
}

class _InteraccionesContenidoState extends State<InteraccionesContenido> {
  bool ocupado = false;
  bool? activa;
  int cambio = 0, nuevos = 0;
  int? baseReacciones, baseComentarios;
  @override
  void initState() {
    super.initState();
    cargarTotales();
  }

  Future<void> cargarTotales() async {
    try {
      final datos = await context.read<ContenidoRepository>().estadisticas(
        widget.coleccion,
        widget.id,
      );
      if (mounted && !ocupado && cambio == 0 && nuevos == 0) {
        setState(() {
          baseReacciones =
              widget.reacciones +
              (datos[widget.coleccion == 'boletin'
                          ? 'contadorLikes'
                          : 'contadorOraciones']
                      as int? ??
                  0);
          baseComentarios =
              widget.comentarios + (datos['contadorComentarios'] as int? ?? 0);
        });
      }
    } catch (_) {
      /* La tarjeta conserva los totales disponibles. */
    }
  }

  Future<void> reaccionar() async {
    if (ocupado) return;
    setState(() => ocupado = true);
    final repo = context.read<ContenidoRepository>();
    try {
      final anterior =
          activa ?? await repo.reaccion(widget.coleccion, widget.id);
      await repo.reaccionar(widget.coleccion, widget.id, !anterior);
      if (mounted) {
        setState(() {
          activa = !anterior;
          cambio += anterior ? -1 : 1;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorGuardarGestion),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final boletin = widget.coleccion == 'boletin';
    return Wrap(
      children: [
        TextButton.icon(
          onPressed: ocupado ? null : reaccionar,
          icon: AppIcon(
            boletin
                ? (activa == true ? AppIcons.corazonActivo : AppIcons.corazon)
                : AppIcons.orar,
            size: 20,
            color: boletin && activa == true
                ? null
                : Theme.of(context).colorScheme.primary,
          ),
          label: Text(
            '${boletin ? l.meGustaContenido : l.orarContenido} (${((baseReacciones ?? widget.reacciones) + cambio).clamp(0, 1 << 31)})',
          ),
        ),
        TextButton.icon(
          onPressed: () async {
            final usuario = context.read<AuthViewModel>().usuario;
            final repo = context.read<ContenidoRepository>();
            await showModalBottomSheet<void>(
              isScrollControlled: true,
              useSafeArea: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? .55
                    : .25,
              ),
              constraints: const BoxConstraints(maxWidth: 600),
              context: context,
              builder: (_) => PanelComentarios(
                repo: repo,
                uid: usuario?.idUsuario ?? '',
                nombre: usuario?.nombreCompleto ?? '',
                fotoUrl: usuario?.fotoUrl ?? '',
                coleccion: widget.coleccion,
                id: widget.id,
                alEnviar: () {
                  if (mounted) setState(() => nuevos++);
                },
              ),
            );
          },
          icon: AppIcon(
            boletin ? AppIcons.comentario : AppIcons.comentarioOracion,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: Text(
            '${l.comentariosContenido} (${(baseComentarios ?? widget.comentarios) + nuevos})',
          ),
        ),
      ],
    );
  }
}
