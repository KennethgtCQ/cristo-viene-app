import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppAgregar extends StatelessWidget {
  const AppAgregar({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.compacto = false,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: Size.square(compacto ? 42 : 48),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        backgroundColor: t.campoFondo,
        foregroundColor: t.opcionTexto,
        side: BorderSide(color: t.cerrarBorde, width: compacto ? 1 : 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compacto ? 14 : 16),
        ),
      ),
      icon: compacto
          ? Stack(
              alignment: Alignment.center,
              children: [
                Container(width: 19, height: 1.5, color: t.opcionTexto),
                Container(width: 1.5, height: 19, color: t.opcionTexto),
              ],
            )
          : const Icon(Icons.add_rounded, size: 30),
    );
  }
}
