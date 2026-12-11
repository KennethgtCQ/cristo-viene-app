import 'package:flutter/material.dart';
import 'app_icon.dart';
import '../constants/app_icons.dart';
import '../constants/app_sizes.dart';
import '../theme/app_tokens.dart';

/// Fila seleccionable con radio a la derecha (género, idioma...).
class AppOpcionRadio extends StatelessWidget {
  const AppOpcionRadio({
    super.key,
    required this.texto,
    required this.seleccionada,
    required this.onTap,
    this.mostrarFondo = true,
  });

  final String texto;
  final bool seleccionada;
  final VoidCallback onTap;
  final bool mostrarFondo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: seleccionada,
      child: Material(
        color: mostrarFondo ? t.campoFondo : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radio),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: AppSizes.alturaControl,
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              children: [
                Expanded(child: Text(texto, style: t.campo.copyWith(fontSize: 14))),
                AppIcon(
                  seleccionada ? AppIcons.radioElegido : AppIcons.radioLibre,
                  size: 22,
                  color: seleccionada ? t.acento : t.terciario,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
