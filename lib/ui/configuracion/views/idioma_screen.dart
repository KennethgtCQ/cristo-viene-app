import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_opcion_radio.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/view_models/preferencias_view_model.dart';

class IdiomaScreen extends StatelessWidget {
  const IdiomaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = context.watch<PreferenciasViewModel>();
    final idiomaActual = vm.preferencias.idioma;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.idioma,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                16,
                AppSizes.paddingPantalla,
                0,
              ),
              child: Text(
                l10n.seleccionaIdioma,
                style: context.tokens.subtituloTenue,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingPantalla,
              ),
              child: Column(
                children: [
                  AppOpcionRadio(
                    texto: l10n.espanol,
                    seleccionada: idiomaActual == 'es',
                    onTap: () => context
                        .read<PreferenciasViewModel>()
                        .cambiarIdioma('es'),
                  ),
                  const SizedBox(height: 12),
                  AppOpcionRadio(
                    texto: l10n.ingles,
                    seleccionada: idiomaActual == 'en',
                    onTap: () => context
                        .read<PreferenciasViewModel>()
                        .cambiarIdioma('en'),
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
