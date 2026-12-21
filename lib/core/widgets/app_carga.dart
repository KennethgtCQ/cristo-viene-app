import 'package:flutter/material.dart';

import 'app_logo.dart';
import 'esqueleto.dart';
import 'pulso_carga.dart';

class AppCarga extends StatelessWidget {
  const AppCarga({super.key, this.tamano = 24, this.sobreFondoOscuro})
    : _pantalla = false;

  const AppCarga.pantalla({super.key})
    : _pantalla = true,
      tamano = AppLogo.anchoPredeterminado,
      sobreFondoOscuro = null;

  final bool _pantalla;
  final double tamano;
  final bool? sobreFondoOscuro;

  static Widget imagen(
    BuildContext context,
    Widget imagen,
    int? cuadro,
    bool inmediata,
  ) {
    if (inmediata || cuadro != null) return imagen;
    return Stack(
      alignment: Alignment.center,
      children: [
        imagen,
        const Positioned.fill(child: EsqueletoImagen()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: SizedBox.square(
      dimension: tamano,
      child: _pantalla
          ? PulsoCarga(
              child: AppLogo(
                ancho: tamano,
                sobreFondoOscuro:
                    Theme.of(context).brightness == Brightness.dark,
              ),
            )
          : CircularProgressIndicator(
              strokeWidth: 2.2,
              semanticsLabel:
                  Localizations.localeOf(context).languageCode == 'en'
                  ? 'Loading'
                  : 'Cargando',
              color: switch (sobreFondoOscuro) {
                true => Colors.white,
                false => Colors.black,
                null => Theme.of(context).colorScheme.primary,
              },
            ),
    ),
  );
}
