import 'package:flutter/material.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../data/models/preferencias_locales.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/view_models/preferencias_view_model.dart';

class AparienciaScreen extends StatelessWidget {
  const AparienciaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<PreferenciasViewModel>();
    final p = vm.preferencias;
    final colorActual = p.colorAcento == null ? null : Color(p.colorAcento!);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.apariencia,
              onAtras: () => context.canPop() ? context.pop() : context.go('/configuracion'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingPantalla, 16, AppSizes.paddingPantalla, 32),
                children: [
                  Text(l10n.personalizaApariencia, style: t.subtituloTenue),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: t.campoFondo,
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---- Tema ----
                        Text(l10n.tema, style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        _SelectorSegmento<ModoTema>(
                          opciones: [
                            (ModoTema.claro, l10n.claro),
                            (ModoTema.oscuro, l10n.oscuro),
                            (ModoTema.sistema, l10n.sistema),
                          ],
                          seleccionado: p.tema,
                          onSeleccion: (v) => vm.cambiarTema(v),
                        ),
                        Divider(color: t.divisor, height: 32),

                        // ---- Colores de acento ----
                        Text(l10n.coloresAcento, style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(l10n.coloresAcentoDesc, style: t.cardDetalle),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (final c in AppColors.acentos) ...[
                              _CirculoAcento(
                                color: c,
                                seleccionado: colorActual == c ||
                                    (colorActual == null &&
                                        c == (t.esOscuro ? AppColors.amarillo : AppColors.azul)),
                                onTap: () => vm.cambiarAcento(c.toARGB32()),
                              ),
                              const SizedBox(width: 14),
                            ],
                          ],
                        ),
                        Divider(color: t.divisor, height: 32),

                        // ---- Tamaño de texto ----
                        Text(l10n.tamanoTexto, style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(l10n.tamanoTextoDesc, style: t.cardDetalle),
                        const SizedBox(height: 10),
                        _SelectorSegmento<TamanoTexto>(
                          opciones: [
                            (TamanoTexto.pequeno, l10n.pequeno),
                            (TamanoTexto.normal, l10n.normal),
                            (TamanoTexto.grande, l10n.grande),
                          ],
                          seleccionado: p.tamanoTexto,
                          onSeleccion: (v) => vm.cambiarTamanoTexto(v),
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

class _CirculoAcento extends StatelessWidget {
  const _CirculoAcento({
    required this.color,
    required this.seleccionado,
    required this.onTap,
  });

  final Color color;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        selected: seleccionado,
        child: AppIcon(
          seleccionado ? AppIcons.acentoElegido : AppIcons.acentoLibre,
          size: 36,
          color: color,
        ),
      ),
    );
  }
}

class _SelectorSegmento<T> extends StatelessWidget {
  const _SelectorSegmento({
    required this.opciones,
    required this.seleccionado,
    required this.onSeleccion,
  });

  final List<(T, String)> opciones;
  final T seleccionado;
  final ValueChanged<T> onSeleccion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        for (var i = 0; i < opciones.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => onSeleccion(opciones[i].$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 36,
                decoration: BoxDecoration(
                  color: seleccionado == opciones[i].$1 ? t.acento : t.tabNoSeleccionada,
                  borderRadius: BorderRadius.circular(AppSizes.radioPildora),
                ),
                alignment: Alignment.center,
                child: Text(
                  opciones[i].$2,
                  style: seleccionado == opciones[i].$1
                      ? t.tab.copyWith(color: t.sobreAcento, fontSize: 13)
                      : t.tabNoSeleccionadaTexto.copyWith(fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
