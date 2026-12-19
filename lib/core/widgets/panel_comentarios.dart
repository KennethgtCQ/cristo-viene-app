import 'package:flutter/material.dart';

import '../../data/repositories/contenido_repository.dart';
import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';
import 'foto_autor.dart';
import 'lista_paginada.dart';

class PanelComentarios extends StatefulWidget {
  const PanelComentarios({
    super.key,
    required this.repo,
    required this.uid,
    required this.nombre,
    this.fotoUrl = '',
    required this.coleccion,
    required this.id,
    required this.alEnviar,
  });
  final ContenidoRepository repo;
  final String uid, nombre, coleccion, id;
  final String fotoUrl;
  final VoidCallback alEnviar;

  @override
  State<PanelComentarios> createState() => _PanelComentariosState();
}

class _PanelComentariosState extends State<PanelComentarios> {
  final texto = TextEditingController();
  final foco = FocusNode();
  final scroll = ScrollController();
  final enviados = <Comentario>[];
  final abiertos = <String>{};
  Comentario? destino;
  bool enviando = false;
  String? error;

  @override
  void dispose() {
    texto.dispose();
    foco.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> enviar() async {
    final valor = texto.text.trim();
    if (valor.isEmpty || enviando) return;
    final padre = destino;
    setState(() {
      enviando = true;
      error = null;
    });
    try {
      final nuevo = await widget.repo.comentar(
        widget.coleccion,
        widget.id,
        valor,
        respuestaA: padre,
      );
      widget.alEnviar();
      if (!mounted) return;
      texto.clear();
      setState(() {
        enviados.insert(0, nuevo);
        if (padre != null) abiertos.add(padre.id);
        destino = null;
      });
      if (padre == null && scroll.hasClients) {
        scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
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
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: teclado),
      child: FractionallySizedBox(
        heightFactor: teclado > 0 ? 1 : .92,
        child: Material(
          color: t.fondo,
          elevation: 10,
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
          child: Column(
            children: [
              Container(
                color: t.campoFondo,
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l.comentariosContenido, style: t.titulo),
                    ),
                    IconButton(
                      tooltip: l.cerrar,
                      onPressed: () => Navigator.pop(context),
                      icon: AppIcon(
                        AppIcons.cerrar,
                        size: 24,
                        color: t.terciario,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListaPaginada<Comentario>(
                  primera: () => widget.repo.paginaComentarios(
                    widget.coleccion,
                    widget.id,
                  ),
                  id: (c) => c.id,
                  builder: lista,
                ),
              ),
              editor(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget lista(BuildContext context, List<Comentario> pagina, Widget pie) {
    final t = context.tokens;
    final todos = {
      for (final c in [...enviados, ...pagina]) c.id: c,
    };
    final hijos = <String, List<Comentario>>{};
    final raices = <Comentario>[];
    for (final c in todos.values) {
      final padre = todos[c.idPadre] ?? todos[c.idRaiz];
      if (padre == null || padre.id == c.id) {
        raices.add(c);
      } else {
        (hijos[padre.id] ??= []).add(c);
      }
    }
    if (raices.isEmpty && todos.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(40),
        children: [
          Text(
            ingles(context)
                ? 'Be the first to comment.'
                : 'Sé el primero en comentar.',
            style: t.descripcion,
            textAlign: TextAlign.center,
          ),
          pie,
        ],
      );
    }
    final filas = <(Comentario, int)>[];
    final cantidades = <String, int>{};
    final vistos = <String>{};
    // Recorrido iterativo para que los hilos largos no agoten la pila.
    final pila = [for (final c in raices.reversed) (c, 0, false)];
    while (pila.isNotEmpty) {
      final (c, nivel, fin) = pila.removeLast();
      final respuestas = hijos[c.id] ?? const <Comentario>[];
      if (fin) {
        cantidades[c.id] = respuestas.fold<int>(
          0,
          (n, r) => n + 1 + (cantidades[r.id] ?? 0),
        );
        continue;
      }
      if (!vistos.add(c.id)) continue;
      if (nivel >= 0) filas.add((c, nivel));
      pila.add((c, nivel, true));
      for (final r in respuestas.reversed) {
        pila.add((
          r,
          nivel >= 0 && abiertos.contains(c.id) ? nivel + 1 : -1,
          false,
        ));
      }
    }
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: filas.length + 1,
      itemBuilder: (context, i) {
        if (i == filas.length) return pie;
        final (c, nivel) = filas[i];
        final n = cantidades[c.id] ?? 0;
        final abierto = abiertos.contains(c.id);
        final propio = widget.uid.isNotEmpty && c.idAutor == widget.uid;
        final hijo = nivel > 0;
        final ver = ingles(context)
            ? (abierto ? 'Hide' : 'View')
            : (abierto ? 'Ocultar' : 'Ver');
        final unidad = ingles(context)
            ? (n == 1 ? 'reply' : 'replies')
            : (n == 1 ? 'respuesta' : 'respuestas');
        return Container(
          key: ValueKey(c.id),
          margin: EdgeInsets.only(
            left: hijo ? 52 + 24.0 * (nivel - 1).clamp(0, 2) : 0,
          ),
          decoration: BoxDecoration(
            border: Border(
              top: !hijo && i > 0
                  ? BorderSide(color: t.divisor)
                  : BorderSide.none,
              left: hijo ? BorderSide(color: t.divisor) : BorderSide.none,
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            hijo ? 16 : 0,
            hijo ? 10 : 14,
            0,
            hijo ? 10 : 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar(c.autor, hijo ? 28 : 36, propio, c.autorFotoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(c.autor, style: t.campo.copyWith(fontSize: 12)),
                        Text('•', style: t.lugar.copyWith(fontSize: 10)),
                        Text(
                          tiempo(c.fecha),
                          style: t.textoBienvenida.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          if (c.mencion?.isNotEmpty == true)
                            TextSpan(
                              text: '@${c.mencion} ',
                              style: TextStyle(
                                color: t.acento,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          TextSpan(text: c.texto),
                        ],
                      ),
                      style: t.descripcion.copyWith(height: 1.35),
                    ),
                    InkWell(
                      onTap: enviando
                          ? null
                          : () {
                              setState(() => destino = c);
                              foco.requestFocus();
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Text(
                          ingles(context) ? 'Reply' : 'Responder',
                          style: t.campo.copyWith(fontSize: 11),
                        ),
                      ),
                    ),
                    if (n > 0)
                      InkWell(
                        onTap: () => setState(() {
                          if (abierto) {
                            abiertos.remove(c.id);
                          } else {
                            abiertos.add(c.id);
                          }
                        }),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '$ver $n $unidad',
                            style: t.campo.copyWith(
                              fontSize: 12,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool ingles(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en';

  String tiempo(DateTime fecha) {
    final d = DateTime.now().difference(fecha);
    if (d.inMinutes < 1) {
      return ingles(context) ? 'Just now' : 'Hace un momento';
    }
    final valor = d.inHours < 1
        ? '${d.inMinutes} min'
        : d.inDays < 1
        ? '${d.inHours} h'
        : '${d.inDays} d';
    return ingles(context) ? '$valor ago' : 'Hace $valor';
  }

  Widget avatar(String nombre, double size, bool propio, String foto) {
    final t = context.tokens;
    final letras = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first)
        .join()
        .toUpperCase();
    return FotoAutor(
      url: propio && widget.fotoUrl.isNotEmpty ? widget.fotoUrl : foto,
      tamano: size,
      alternativa: CircleAvatar(
        radius: size / 2,
        backgroundColor: propio ? t.acento : t.campoFondo,
        child: FittedBox(
          child: Text(
            letras.isEmpty ? '?' : letras,
            style: t.cardTitulo.copyWith(
              fontSize: size == 28 ? 11 : 13,
              color: propio ? t.sobreAcento : t.principal,
            ),
          ),
        ),
      ),
    );
  }

  Widget editor(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divisor)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            avatar(widget.nombre, 40, true, widget.fotoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: ListenableBuilder(
                listenable: foco,
                builder: (context, child) => Container(
                  decoration: BoxDecoration(
                    color: t.campoFondo,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: foco.hasFocus ? t.acento : Colors.transparent,
                    ),
                  ),
                  padding: const EdgeInsets.only(left: 15, right: 5),
                  child: child,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (destino != null)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ingles(context)
                                  ? 'Replying to ${destino!.autor}'
                                  : 'Respondiendo a ${destino!.autor}',
                              overflow: TextOverflow.ellipsis,
                              style: t.cardDetalle.copyWith(fontSize: 11),
                            ),
                          ),
                          IconButton(
                            tooltip: l.cancelar,
                            visualDensity: VisualDensity.compact,
                            icon: AppIcon(
                              AppIcons.cerrar,
                              size: 14,
                              color: t.terciario,
                            ),
                            onPressed: enviando
                                ? null
                                : () => setState(() => destino = null),
                          ),
                        ],
                      ),
                    TextField(
                      controller: texto,
                      focusNode: foco,
                      readOnly: enviando,
                      maxLength: 300,
                      style: t.campo,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => enviar(),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: ingles(context)
                            ? 'Add comment...'
                            : 'Agregar comentario...',
                        hintStyle: t.placeholder,
                        errorText: error,
                        errorMaxLines: 2,
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            ValueListenableBuilder(
              valueListenable: texto,
              builder: (context, valor, child) {
                final activo = valor.text.trim().isNotEmpty && !enviando;
                return IconButton(
                  tooltip: l.enviar,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(50),
                    backgroundColor: t.acento,
                    disabledBackgroundColor: t.acento.withValues(alpha: .4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: activo ? enviar : null,
                  icon: enviando
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: t.sobreAcento,
                          ),
                        )
                      : AppIcon(
                          AppIcons.enviar,
                          size: 20,
                          color: t.sobreAcento.withValues(
                            alpha: activo ? 1 : .4,
                          ),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
