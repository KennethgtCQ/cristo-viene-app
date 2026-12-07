import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';

/// Fila con título, descripción y un Switch.
class FilaToggle extends StatelessWidget {
  const FilaToggle({
    super.key,
    this.mostrarSeparador = true,
    required this.titulo,
    required this.descripcion,
    required this.valor,
    required this.onChanged,
  });

  final bool mostrarSeparador;
  final String titulo;
  final String descripcion;
  final bool valor;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: mostrarSeparador
            ? BoxDecoration(
                border: Border(bottom: BorderSide(color: t.divisor, width: 0.5)),
              )
            : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(descripcion, style: t.cardDetalle),
              ],
            ),
          ),
          Switch(
            value: valor,
            activeThumbColor: t.acento,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
