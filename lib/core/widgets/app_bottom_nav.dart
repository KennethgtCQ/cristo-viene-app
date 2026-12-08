import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.icono, required this.etiqueta});
  final String icono;
  final String etiqueta;
}

/// Barra de navegación inferior con icono y etiqueta en cada destino.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.indiceActual,
    required this.onSeleccion,
  });

  final List<AppBottomNavItem> items;
  final int indiceActual;
  final ValueChanged<int> onSeleccion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(color: t.barraFondo, boxShadow: t.sombraBarra),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.margenBarra),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AppSizes.androidNativo ? 88 : AppSizes.alturaBarraNav,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == indiceActual,
                        label: items[i].etiqueta,
                        child: InkWell(
                          onTap: () => onSeleccion(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppIcon(
                                  items[i].icono,
                                  size: 24,
                                  color: i == indiceActual
                                      ? t.acento
                                      : t.iconoInactivo,
                                ),
                                const SizedBox(height: 2),
                                ExcludeSemantics(
                                  child: Text(
                                    items[i].etiqueta,
                                    textAlign: TextAlign.center,
                                    style: t.cardDetalle.copyWith(
                                      color: i == indiceActual
                                          ? t.principal
                                          : t.secundario,
                                      fontWeight: i == indiceActual
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
