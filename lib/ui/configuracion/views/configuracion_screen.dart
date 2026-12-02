import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/widgets/item_menu_mas.dart';

class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.configuracion,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/mas'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  24,
                  AppSizes.paddingPantalla,
                  32,
                ),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: t.campoFondo,
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        ItemMenuMas(
                          icono: AppIcons.campana,
                          etiqueta: l10n.notificaciones,
                          onTap: () =>
                              context.push('/configuracion/notificaciones'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.candado,
                          etiqueta: l10n.seguridad,
                          onTap: () => context.push('/configuracion/seguridad'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.biblia,
                          etiqueta: l10n.idioma,
                          onTap: () => context.push('/configuracion/idioma'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.check,
                          etiqueta: l10n.apariencia,
                          onTap: () =>
                              context.push('/configuracion/apariencia'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.grupo,
                          etiqueta: l10n.informacionFamiliar,
                          onTap: () => context.push('/configuracion/familia'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
