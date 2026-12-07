import 'package:flutter/material.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_icon.dart';

/// Fila de dato de perfil con etiqueta, valor y flecha de navegación.
class FilaPerfil extends StatelessWidget {
  const FilaPerfil({
    super.key,
    this.mostrarSeparador = true,
    required this.etiqueta,
    required this.valor,
    required this.onTap,
  });

  final bool mostrarSeparador;
  final String etiqueta;
  final String valor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Container(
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
                  Text(etiqueta, style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(valor, style: t.descripcion),
                ],
              ),
            ),
            AppIcon(AppIcons.flechaDerecha, size: 18, color: t.secundario),
          ],
        ),
      ),
    );
  }
}
