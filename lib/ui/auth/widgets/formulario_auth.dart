import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_encabezado.dart';

class FormularioAuth extends StatelessWidget {
  const FormularioAuth({
    super.key,
    required this.child,
    this.margenHorizontal = AppSizes.paddingAuth,
    this.espacioSuperior = 43,
    this.onAtras,
  });

  static const anchoMaximo = 440.0;

  final Widget child;
  final double margenHorizontal;
  final double espacioSuperior;
  final VoidCallback? onAtras;

  @override
  Widget build(BuildContext context) {
    final regresar = onAtras;
    return LayoutBuilder(
      builder: (context, espacio) {
        final margen = espacio.maxWidth < 360 ? 16.0 : margenHorizontal;
        final superior = (espacio.maxHeight * 0.05)
            .clamp(12.0, regresar == null ? espacioSuperior : 24.0)
            .toDouble();
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            margen,
            superior,
            margen,
            24,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: anchoMaximo),
              child: SizedBox(
                width: double.infinity,
                child: regresar == null
                    ? child
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppBotonAtras(onPressed: regresar),
                          ),
                          child,
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
