import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppAgregar extends StatelessWidget {
  const AppAgregar({super.key, required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
        backgroundColor: t.campoFondo,
        foregroundColor: t.opcionTexto,
        side: BorderSide(color: t.cerrarBorde, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: const Icon(Icons.add_rounded, size: 30),
    );
  }
}
