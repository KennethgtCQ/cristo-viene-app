import 'dart:convert';

import 'package:flutter/services.dart';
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
                          icono: AppIcons.biblia,
                          etiqueta: 'Acerca de · Créditos de la Biblia',
                          onTap: () async {
                            final creditos = jsonDecode(
                              await rootBundle.loadString(
                                'assets/data/biblia_creditos.json',
                              ),
                            ) as List;
                            if (!context.mounted) return;
                            await showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Créditos de la Biblia'),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final c in creditos)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 16,
                                          ),
                                          child: SelectableText(
                                            '${c["nombre"]} (${c["version"]})\n${c["aviso"]}\n${c["fuente"]}',
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        ItemMenuMas(
                          icono: AppIcons.campana,
                          etiqueta: l10n.notificaciones,
                          onTap: () =>
                              context.push('/configuracion/notificaciones'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.seguridad,
                          etiqueta: l10n.seguridad,
                          onTap: () => context.push('/configuracion/seguridad'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.idioma,
                          etiqueta: l10n.idioma,
                          onTap: () => context.push('/configuracion/idioma'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.apariencia,
                          etiqueta: l10n.apariencia,
                          onTap: () =>
                              context.push('/configuracion/apariencia'),
                        ),
                        ItemMenuMas(
                          icono: AppIcons.grupo,
                          mostrarSeparador: false,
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
