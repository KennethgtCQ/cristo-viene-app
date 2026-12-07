import 'package:flutter/material.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon.dart';

/// Ítem de lista del menú Más: ícono, etiqueta y flecha.
class ItemMenuMas extends StatelessWidget {
  const ItemMenuMas({
    super.key,
    this.mostrarSeparador = true,
    required this.icono,
    required this.etiqueta,
    required this.onTap,
    this.peligro = false,
  });

  final bool mostrarSeparador;
  final String icono;
  final String etiqueta;
  final VoidCallback onTap;
  final bool peligro;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = peligro ? const Color(0xFFD64545) : t.principal;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: AppSizes.alturaControl + 10,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: mostrarSeparador
            ? BoxDecoration(
                border: Border(bottom: BorderSide(color: t.divisor, width: 0.5)),
              )
            : null,
        child: Row(
          children: [
            AppIcon(icono, size: 22, color: color),
            const SizedBox(width: 16),
            Expanded(child: Text(etiqueta, style: t.campo.copyWith(color: color))),
            AppIcon(AppIcons.flechaDerecha, size: 18, color: t.secundario),
          ],
        ),
      ),
    );
  }
}
