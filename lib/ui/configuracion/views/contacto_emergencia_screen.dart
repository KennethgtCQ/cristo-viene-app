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

class ContactoEmergenciaScreen extends StatefulWidget {
  const ContactoEmergenciaScreen({super.key});

  @override
  State<ContactoEmergenciaScreen> createState() =>
      _ContactoEmergenciaScreenState();
}

class _ContactoEmergenciaScreenState extends State<ContactoEmergenciaScreen> {
  ContactoEmergencia? _contacto;

  @override
  void initState() {
    super.initState();
    context
        .read<FamiliaRepository>()
        .contactoEmergencia()
        .then((c) {
          if (mounted) setState(() => _contacto = c);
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
    if (_contacto == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<FamiliaRepository>().guardarContactoEmergencia(
        _contacto!,
      );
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
    final c = _contacto;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.contactoEmergencia,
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
                            etiqueta: l10n.nombre2,
                            valor: c?.nombre ?? '—',
                            onTap: () async {
                              if (c == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.nombre2,
                                c.nombre,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _contacto = ContactoEmergencia(
                                    nombre: valor,
                                    telefono: c.telefono,
                                    relacion: c.relacion,
                                  ),
                                );
                              }
                            },
                          ),
                          FilaPerfil(
                            etiqueta: l10n.telefonoLabel,
                            valor: c?.telefono ?? '—',
                            onTap: () async {
                              if (c == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.telefonoLabel,
                                c.telefono,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _contacto = ContactoEmergencia(
                                    nombre: c.nombre,
                                    telefono: valor,
                                    relacion: c.relacion,
                                  ),
                                );
                              }
                            },
                          ),
                          FilaPerfil(
                            mostrarSeparador: false,
                            etiqueta: l10n.relacion,
                            valor: c?.relacion ?? '—',
                            onTap: () async {
                              if (c == null) return;
                              final valor = await editarCampo(
                                context,
                                l10n.relacion,
                                c.relacion,
                              );
                              if (mounted && valor != null) {
                                setState(
                                  () => _contacto = ContactoEmergencia(
                                    nombre: c.nombre,
                                    telefono: c.telefono,
                                    relacion: valor,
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
