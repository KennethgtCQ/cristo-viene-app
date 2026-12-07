import 'lista_paginada.dart';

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
            await showDialog<void>(
              context: context,
              builder: (_) => _Comentarios(
                repo: context.read<ContenidoRepository>(),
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

class _Comentarios extends StatefulWidget {
  const _Comentarios({
    required this.repo,
    required this.coleccion,
    required this.id,
    required this.alEnviar,
  });
  final ContenidoRepository repo;
  final String coleccion, id;
  final VoidCallback alEnviar;
  @override
  State<_Comentarios> createState() => _ComentariosState();
}

class _ComentariosState extends State<_Comentarios> {
  final enviados = <Comentario>[];
  final texto = TextEditingController();
  bool enviando = false;
  String? error;
  @override
  void dispose() {
    texto.dispose();
    super.dispose();
  }

  Future<void> enviar() async {
    final valor = texto.text.trim();
    if (valor.isEmpty || enviando) return;
    setState(() {
      enviando = true;
      error = null;
    });
    try {
      final id = await widget.repo.comentar(widget.coleccion, widget.id, valor);
      widget.alEnviar();
      if (mounted) {
        texto.clear();
        setState(() => enviados.insert(0, (id: id, texto: valor)));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = AppLocalizations.of(context).errorGuardarGestion,
        );
      }
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(AppLocalizations.of(context).comentariosContenido),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListaPaginada<Comentario>(
              primera: () =>
                  widget.repo.paginaComentarios(widget.coleccion, widget.id),
              id: (c) => c.id,
              builder: (context, items, pie) {
                final lista = {
                  for (final c in [...enviados, ...items]) c.id: c,
                };
                return ListView(
                  shrinkWrap: true,
                  children: [
                    if (lista.isEmpty)
                      const Text('Todavía no hay comentarios.'),
                    for (final c in lista.values)
                      ListTile(title: Text(c.texto)),
                    pie,
                  ],
                );
              },
            ),
          ),
          TextField(
            controller: texto,
            enabled: !enviando,
            maxLength: 2000,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).escribeComentario,
              errorText: error,
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppLocalizations.of(context).cerrar),
      ),
      FilledButton.icon(
        icon: AppIcon(
          AppIcons.enviar,
          size: 18,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        onPressed: enviando ? null : enviar,
        label: Text(AppLocalizations.of(context).enviar),
      ),
    ],
  );
}
