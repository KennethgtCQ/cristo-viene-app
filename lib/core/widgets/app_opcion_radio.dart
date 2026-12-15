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
  });

  final String texto;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      checked: seleccionada,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onTap: onTap,
          child: Container(
            height: AppSizes.alturaControl,
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              children: [
                Expanded(
                  child: Text(texto, style: t.campo.copyWith(fontSize: 14)),
                ),
                Builder(
                  builder: (context) => DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Focus.of(context).hasFocus ? t.campoFondo : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: AppIcon(
                        seleccionada
                            ? AppIcons.radioElegido
                            : AppIcons.radioLibre,
                        size: 22,
                        color: seleccionada ? t.acento : t.terciario,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
