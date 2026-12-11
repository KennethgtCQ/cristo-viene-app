import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../data/services/biblia/biblia_service.dart';

class LecturaCapitulo extends StatefulWidget {
  const LecturaCapitulo({
    super.key,
    required this.versiculos,
    required this.colores,
    required this.claveDe,
    required this.onTap,
  });

  final List<Verso> versiculos;
  final Map<int, String> colores;
  final GlobalKey Function(int) claveDe;
  final ValueChanged<Verso> onTap;

  @override
  State<LecturaCapitulo> createState() => _LecturaCapituloState();
}

class _LecturaCapituloState extends State<LecturaCapitulo> {
  final gestos = <int, TapGestureRecognizer>{};

  @override
  void dispose() {
    for (final gesto in gestos.values) {
      gesto.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fragmentos = <InlineSpan>[];
    for (final v in widget.versiculos) {
      final fondo = switch (widget.colores[v.numero]) {
        'amarillo' => Colors.amber.withAlpha(65),
        'azul' => Colors.blue.withAlpha(65),
        _ => null,
      };
      if (fragmentos.isNotEmpty) {
        fragmentos.add(
          TextSpan(text: v.parrafo || v.titulo.isNotEmpty ? '\n' : ' '),
        );
      }
      if (v.titulo.isNotEmpty) {
        fragmentos.add(
          TextSpan(
            text: '${v.titulo}\n',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      }
      fragmentos.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            key: widget.claveDe(v.numero),
            onTap: () => widget.onTap(v),
            child: Text(
              v.etiqueta,
              style: t.cardDetalle.copyWith(backgroundColor: fondo),
            ),
          ),
        ),
      );
      final gesto = gestos.putIfAbsent(v.numero, TapGestureRecognizer.new)
        ..onTap = () => widget.onTap(v);
      void agregar(String texto, {bool rojo = false}) {
        fragmentos.add(
          TextSpan(
            text: texto,
            style: TextStyle(
              backgroundColor: fondo,
              color: rojo
                  ? (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xffef8790)
                        : const Color(0xff982f40))
                  : null,
            ),
            recognizer: gesto,
          ),
        );
      }

      agregar('\u00a0');
      var inicio = 0;
      for (final tramo in v.rojos) {
        if (tramo.start < inicio || tramo.end > v.texto.length) continue;
        if (tramo.start > inicio) {
          agregar(v.texto.substring(inicio, tramo.start));
        }
        agregar(v.texto.substring(tramo.start, tramo.end), rojo: true);
        inicio = tramo.end;
      }
      if (inicio < v.texto.length) agregar(v.texto.substring(inicio));
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Text.rich(
            TextSpan(children: fragmentos),
            style: t.campo.copyWith(
              fontFamily: 'serif',
              fontSize: 22,
              height: 1.65,
            ),
          ),
        ),
      ),
    );
  }
}
