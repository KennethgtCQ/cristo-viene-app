import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_agregar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/familia.dart';
import '../../../data/repositories/familia_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/widgets/avatar_perfil.dart';

class MiembrosFamiliaScreen extends StatefulWidget {
  const MiembrosFamiliaScreen({super.key});

  @override
  State<MiembrosFamiliaScreen> createState() => _MiembrosState();
}

class _MiembrosState extends State<MiembrosFamiliaScreen> {
  Future<void> _agregarMiembro(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final nombreCtrl = TextEditingController();
    final relacionCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final correoCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.tarjetaFondo,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radio),
        ),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              hint: l10n.nombre2,
              controller: nombreCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              hint: l10n.relacion,
              controller: relacionCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              hint: l10n.telefonoLabel,
              controller: telCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            const Text(
              'Para invitar a un adulto, indica el correo de su cuenta. Para registrar a un menor sin cuenta, deja el correo vacío.',
            ),
            AppTextField(
              hint: l10n.correoElectronicoLabel,
              controller: correoCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 20),
            AppButton(
              texto: l10n.agregarMiembro,
              onPressed: () async {
                final nombre = nombreCtrl.text.trim();
                if (nombre.isEmpty) return;
                try {
                  await context.read<FamiliaRepository>().agregarMiembro(
                    MiembroFamilia(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      nombre: nombre,
                      relacion: relacionCtrl.text.trim(),
                      telefono: telCtrl.text.trim(),
                      correo: correoCtrl.text.trim(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (_) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(l10n.errorGuardarGestion)),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 10),
            AppButton(
              texto: l10n.cancelar,
              tipo: AppButtonTipo.cerrar,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(14, AppSizes.margenSuperiorBarra, 17, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kToolbarHeight),
                child: Row(
                  children: [
                    AppBotonAtras(
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/configuracion/familia'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.miembrosFamilia,
                        style: t.titulo.copyWith(fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppAgregar(
                      compacto: true,
                      tooltip: l10n.agregarMiembro,
                      onPressed: () => _agregarMiembro(context),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<MiembroFamilia>>(
                future: context.read<FamiliaRepository>().miembros(),
                builder: (context, snap) {
                  final lista = snap.data ?? [];
                  if (lista.isEmpty) {
                    return Center(child: Text(l10n.sinContenido));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      32,
                    ),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) =>
                        Divider(color: t.divisor, height: 1),
                    itemBuilder: (_, i) {
                      final m = lista[i];
                      final inicial = m.nombre.isNotEmpty
                          ? m.nombre[0].toUpperCase()
                          : '';
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        leading: AvatarPerfil(
                          nombre: inicial,
                          fotoUrl: m.fotoUrl,
                          radio: 24,
                        ),
                        title: Text(
                          m.nombre,
                          style: t.cardTitulo.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(m.relacion, style: t.cardDetalle),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: t.secundario,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => _Ficha(miembro: m),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ficha extends StatefulWidget {
  const _Ficha({required this.miembro});
  final MiembroFamilia miembro;
  @override
  State<_Ficha> createState() => _FichaState();
}

class _FichaState extends State<_Ficha> {
  late final m = widget.miembro;
  late String nombre = m.nombre,
      relacion = m.relacion,
      telefono = m.telefono,
      correo = m.correo;
  bool ocupado = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l.miembrosFamilia,
              onAtras: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: AvatarPerfil(
                      nombre: nombre,
                      fotoUrl: m.fotoUrl,
                      radio: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final campo in [
                    (l.nombre2, nombre, (String v) => nombre = v),
                    (l.relacion, relacion, (String v) => relacion = v),
                    (l.telefonoLabel, telefono, (String v) => telefono = v),
                    (
                      l.correoElectronicoLabel,
                      correo,
                      (String v) => correo = v,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        initialValue: campo.$2,
                        onChanged: campo.$3,
                        decoration: InputDecoration(labelText: campo.$1),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: AppButton(
                texto: l.guardarCambios,
                cargando: ocupado,
                onPressed: () async {
                  if (nombre.trim().isEmpty) return;
                  setState(() => ocupado = true);
                  try {
                    await context.read<FamiliaRepository>().actualizarMiembro(
                      MiembroFamilia(
                        id: m.id,
                        nombre: nombre.trim(),
                        relacion: relacion.trim(),
                        telefono: telefono.trim(),
                        correo: correo.trim(),
                        fotoUrl: m.fotoUrl,
                      ),
                    );
                    if (context.mounted) Navigator.pop(context);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.errorGuardarGestion)),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => ocupado = false);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
