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
      if (fragmentos.isNotEmpty) fragmentos.add(const TextSpan(text: ' '));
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
      fragmentos.add(
        TextSpan(
          text: '\u00a0${v.texto.trim()}',
          style: TextStyle(backgroundColor: fondo),
          recognizer: gestos.putIfAbsent(v.numero, TapGestureRecognizer.new)
            ..onTap = () => widget.onTap(v),
        ),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text.rich(
            TextSpan(children: fragmentos),
            style: t.campo.copyWith(fontSize: 20, height: 1.55),
          ),
        ),
      ),
    );
  }
}
