import 'package:flutter/material.dart';

class PulsoCarga extends StatefulWidget {
  const PulsoCarga({super.key, required this.child});
  final Widget child;

  @override
  State<PulsoCarga> createState() => _PulsoCargaState();
}

class _PulsoCargaState extends State<PulsoCarga>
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
    child: FadeTransition(opacity: _pulso, child: widget.child),
  );
}
