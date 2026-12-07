import 'editar_campo.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../data/models/familia.dart';
import '../../../data/repositories/familia_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/widgets/fila_perfil.dart';

class DireccionScreen extends StatefulWidget {
  const DireccionScreen({super.key});

  @override
  State<DireccionScreen> createState() => _DireccionScreenState();
}

class _DireccionScreenState extends State<DireccionScreen> {
  DireccionHogar? _dir;

  @override
  void initState() {
    super.initState();
    context
        .read<FamiliaRepository>()
        .direccion()
        .then((d) {
          if (mounted) setState(() => _dir = d);
        })
        .catchError((Object error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).errorCargarGestion),
              ),
            );
          }
        });
  }

  Future<void> _guardar() async {
    if (_dir == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<FamiliaRepository>().guardarDireccion(_dir!);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cambioGuardado)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = _dir;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.direccion,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion/familia'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  16,
                  AppSizes.paddingPantalla,
                  24,
                ),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: context.tokens.campoFondo,
                        borderRadius: BorderRadius.circular(AppSizes.radio),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          FilaPerfil(
                            etiqueta: l10n.provincia,
                            valor: d?.provincia ?? '—',
                            onTap: () async {
                              if (d == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.provincia,
                                d.provincia,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _dir = DireccionHogar(
                                    provincia: valor,
                                    canton: d.canton,
                                    distrito: d.distrito,
                                  ),
                                );
                              }
                            },
                          ),
                          FilaPerfil(
                            etiqueta: l10n.canton,
                            valor: d?.canton ?? '—',
                            onTap: () async {
                              if (d == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.canton,
                                d.canton,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _dir = DireccionHogar(
                                    provincia: d.provincia,
                                    canton: valor,
                                    distrito: d.distrito,
                                  ),
                                );
                              }
                            },
                          ),
                          FilaPerfil(
                            mostrarSeparador: false,
                            etiqueta: l10n.distrito,
                            valor: d?.distrito ?? '—',
                            onTap: () async {
                              if (d == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.distrito,
                                d.distrito,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _dir = DireccionHogar(
                                    provincia: d.provincia,
                                    canton: d.canton,
                                    distrito: valor,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    AppButton(texto: l10n.guardarCambios, onPressed: _guardar),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
