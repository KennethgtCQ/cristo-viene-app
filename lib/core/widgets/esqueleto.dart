import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import 'app_card.dart';
import 'pulso_carga.dart';

enum TipoTarjeta { evento, publicacion, predica, oracion, resumen, editor }

class EsqueletoImagen extends StatelessWidget {
  const EsqueletoImagen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PulsoCarga(child: _Bloque(radio: 0));
}

class _Bloque extends StatelessWidget {
  const _Bloque({this.ancho, this.alto, this.radio = 6});
  final double? ancho;
  final double? alto;
  final double radio;

  @override
  Widget build(BuildContext context) => Container(
    width: ancho,
    height: alto,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(radio),
    ),
  );
}

class EsqueletoTarjeta extends StatelessWidget {
  const EsqueletoTarjeta(this.tipo, {super.key});
  final TipoTarjeta tipo;

  static Widget _linea(double fraccion, double alto) => FractionallySizedBox(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: fraccion,
    child: _Bloque(alto: alto),
  );

  @override
  Widget build(BuildContext context) {
    final audio = tipo == TipoTarjeta.predica;
    final oracion = tipo == TipoTarjeta.oracion;
    final padding = switch (tipo) {
      TipoTarjeta.evento => const EdgeInsets.all(14),
      TipoTarjeta.predica => const EdgeInsets.fromLTRB(8, 9, 20, 9),
      _ => const EdgeInsets.all(12),
    };
    return AppCard(
      padding: padding,
      child: PulsoCarga(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (tipo != TipoTarjeta.editor) ...[
                  switch (tipo) {
                    TipoTarjeta.evento => const _Bloque(
                      ancho: 74,
                      alto: 82,
                      radio: 15,
                    ),
                    TipoTarjeta.publicacion => Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 130),
                        child: const _Bloque(alto: 100, radio: 15),
                      ),
                    ),
                    TipoTarjeta.predica => const _Bloque(
                      ancho: 72,
                      alto: 72,
                      radio: 10,
                    ),
                    TipoTarjeta.editor => const SizedBox.shrink(),
                    TipoTarjeta.resumen => const _Bloque(
                      ancho: 48,
                      alto: 48,
                      radio: 24,
                    ),
                    TipoTarjeta.oracion => const _Bloque(
                      ancho: 32,
                      alto: 32,
                      radio: 16,
                    ),
                  },
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _linea(.46, 10),
                      const SizedBox(height: 8),
                      _linea(.94, 15),
                      if (!oracion) ...[
                        const SizedBox(height: 8),
                        _linea(.67, 10),
                      ],
                    ],
                  ),
                ),
                if (audio) const _Bloque(ancho: 44, alto: 44, radio: 22),
              ],
            ),
            if (oracion) ...[
              const SizedBox(height: 16),
              _linea(1, 12),
              const SizedBox(height: 8),
              _linea(.75, 12),
              const SizedBox(height: 20),
              _linea(.36, 14),
            ],
          ],
        ),
      ),
    );
  }
}

class EsqueletoLista extends StatelessWidget {
  const EsqueletoLista(
    this.tipo, {
    super.key,
    this.portada,
    this.margen = AppSizes.paddingPantalla,
  });
  final TipoTarjeta tipo;
  final double? portada;
  final double margen;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.symmetric(horizontal: margen, vertical: 8),
    children: [
      if (portada != null) ...[
        PulsoCarga(
          child: _Bloque(alto: portada, radio: AppSizes.radio),
        ),
        const SizedBox(height: 20),
      ],
      for (var i = 0; i < 5; i++) ...[
        EsqueletoTarjeta(tipo),
        const SizedBox(height: 14),
      ],
    ],
  );
}
