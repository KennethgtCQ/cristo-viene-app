import 'package:flutter/material.dart';

import 'app_logo.dart';

class AppCarga extends StatefulWidget {
  const AppCarga({
    super.key,
    this.tamano = 52,
    this.sobreFondoOscuro,
  });

  const AppCarga.pantalla({super.key})
    : tamano = AppLogo.anchoPredeterminado,
      sobreFondoOscuro = null;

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
        const Positioned.fill(child: AppCarga(tamano: 32)),
      ],
    );
  }

  @override
  State<AppCarga> createState() => _AppCargaState();
}

class _AppCargaState extends State<AppCarga>
    with SingleTickerProviderStateMixin {
  late final _pulso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    lowerBound: 0.35,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulso.stop();
      _pulso.value = 1;
    } else if (!_pulso.isAnimating) {
      // Evita un parpadeo indefinido si la red tarda en responder.
      _pulso.repeat(reverse: true, count: 10);
    }
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: Localizations.localeOf(context).languageCode == 'en'
        ? 'Loading'
        : 'Cargando',
    excludeSemantics: true,
    child: Center(
      heightFactor: 1,
      child: SizedBox.square(
        dimension: widget.tamano,
        child: FadeTransition(
          opacity: _pulso,
          child: AppLogo(
            ancho: widget.tamano,
            sobreFondoOscuro: widget.sobreFondoOscuro ??
                Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    ),
  );
}
