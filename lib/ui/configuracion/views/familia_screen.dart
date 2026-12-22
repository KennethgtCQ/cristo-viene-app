import '../../../core/widgets/app_dropdown.dart';
import '../../../core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/familia_repository.dart';
import '../../../data/repositories/familia_repository_firebase.dart';

import 'package:go_router/go_router.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/widgets/item_menu_mas.dart';

class FamiliaScreen extends StatefulWidget {
  const FamiliaScreen({super.key});

  @override
  State<FamiliaScreen> createState() => _FamiliaState();
}

class _FamiliaState extends State<FamiliaScreen> {
  Future<(List<String>, List<String>)>? carga;
  String? elegida;
  Future<(List<String>, List<String>)> cargar(
    FamiliaRepositoryFirebase repo,
  ) async => (await repo.familias(), await repo.invitaciones());
  bool ocupado = false;
  Future<void> ejecutar(
    FamiliaRepositoryFirebase repo,
    Future<void> Function() accion,
  ) async {
    setState(() => ocupado = true);
    try {
      await accion();
      if (mounted) setState(() => carga = cargar(repo));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo actualizar la familia.')),
        );
      }
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    final repo = context.read<FamiliaRepository>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.informacionFamiliar,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  16,
                  AppSizes.paddingPantalla,
                  32,
                ),
                children: [
                  Text(l10n.gestionaFamilia, style: t.subtituloTenue),
                  const SizedBox(height: 20),
                  if (repo is FamiliaRepositoryFirebase)
                    FutureBuilder(
                      future: carga ??= cargar(repo),
                      builder: (ctx, s) {
                        if (s.hasError) {
                          return TextButton(
                            onPressed: () =>
                                setState(() => carga = cargar(repo)),
                            child: Text(l10n.reintentar),
                          );
                        }
                        if (!s.hasData) return const AppCarga();
                        final (familias, invitaciones) = s.data!;
                        final id = familias.contains(elegida)
                            ? elegida
                            : familias.firstOrNull;
                        if (id != null) repo.elegir(id);
                        return Column(
                          children: [
                            for (final inv in invitaciones)
                              ListTile(
                                title: const Text('Invitación familiar'),
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      tooltip: l10n.aprobar,
                                      icon: const Icon(Icons.check),
                                      onPressed: ocupado
                                          ? null
                                          : () => ejecutar(
                                              repo,
                                              () => repo.responder(inv, true),
                                            ),
                                    ),
                                    IconButton(
                                      tooltip: l10n.rechazar,
                                      icon: const Icon(Icons.close),
                                      onPressed: ocupado
                                          ? null
                                          : () => ejecutar(
                                              repo,
                                              () => repo.responder(inv, false),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            if (id == null)
                              FilledButton(
                                onPressed: ocupado
                                    ? null
                                    : () => ejecutar(repo, repo.crear),
                                child: const Text('Crear mi familia'),
                              ),
                            if (familias.length > 1)
                              AppDropdown<String>(
                                value: id,
                                items: [
                                  for (final f in familias)
                                    DropdownMenuItem(
                                      value: f,
                                      child: Text(
                                        'Familia ${familias.indexOf(f) + 1}',
                                      ),
                                    ),
                                ],
                                onChanged: (f) => setState(() => elegida = f),
                              ),
                            if (id != null) _menu(context)
                            else ItemMenuMas(
                              icono: AppIcons.biblia,
                              etiqueta: l10n.direccion,
                              onTap: () => context.push('/configuracion/familia/direccion'),
                            ),
                          ],
                        );
                      },
                    )
                  else
                    _menu(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.campoFondo,
        borderRadius: BorderRadius.circular(AppSizes.radio),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ItemMenuMas(
            icono: AppIcons.grupo,
            etiqueta: l10n.miembrosFamilia,
            onTap: () => context.push('/configuracion/familia/miembros'),
          ),
          ItemMenuMas(
            icono: AppIcons.biblia,
            etiqueta: l10n.direccion,
            onTap: () => context.push('/configuracion/familia/direccion'),
          ),
          ItemMenuMas(
            icono: AppIcons.campana,
            mostrarSeparador: false,
            etiqueta: l10n.contactoEmergencia,
            onTap: () => context.push('/configuracion/familia/contacto'),
          ),
        ],
      ),
    );
  }
}
