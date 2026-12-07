import 'package:image_picker/image_picker.dart';

import '../../../data/services/foto_perfil_service.dart';

import 'package:flutter/material.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../widgets/avatar_perfil.dart';
import '../widgets/fila_perfil.dart';

class EditarPerfilScreen extends StatelessWidget {
  const EditarPerfilScreen({super.key});

  Future<void> _elegir(BuildContext context, ImageSource origen) async {
    final vm = context.read<AuthViewModel>();
    final uid = vm.usuario?.idUsuario;
    if (uid == null) return;
    try {
      final url = await FotoPerfilService.elegir(origen);
      if (context.mounted && url != null) vm.reflejarFotoGuardada(uid, url);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorProcesarImagen),
          ),
        );
      }
    }
  }

  void _editarFoto(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.tarjetaFondo,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radio),
        ),
      ),
      builder: (hoja) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: t.campoFondo,
                borderRadius: BorderRadius.circular(AppSizes.radio),
              ),
              child: Column(
                children: [
                  _ItemBottomSheet(
                    icono: AppIcons.galeria,
                    etiqueta: l10n.seleccionarGaleria,
                    onTap: () {
                      Navigator.pop(hoja);
                      _elegir(context, ImageSource.gallery);
                    },
                  ),
                  Divider(color: t.divisor, height: 1),
                  _ItemBottomSheet(
                    icono: AppIcons.camara,
                    etiqueta: l10n.tomarFoto,
                    onTap: () {
                      Navigator.pop(hoja);
                      _elegir(context, ImageSource.camera);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppButton(
              texto: l10n.cancelar,
              tipo: AppButtonTipo.cerrar,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final usuario = context.watch<AuthViewModel>().usuario;
    if (usuario == null) return const SizedBox.shrink();

    final nombre = usuario.nombreCompleto;
    final correo = usuario.correoElectronico;
    final telefono = usuario.telefono.isEmpty ? '—' : usuario.telefono;
    final locale = Localizations.localeOf(context).toString();
    final fecha = usuario.fechaNacimiento == null
        ? '—'
        : DateFormat.yMMMMd(locale).format(usuario.fechaNacimiento!);
    final genero = switch (usuario.genero?.id) {
      'hombre' => l10n.hombre,
      'mujer' => l10n.mujer,
      _ => '—',
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.editarPerfil,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/mas'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  24,
                  AppSizes.paddingPantalla,
                  32,
                ),
                children: [
                  Center(
                    child: Column(
                      children: [
                        AvatarPerfilEditable(
                          nombre: nombre,
                          fotoUrl: usuario.fotoUrl,
                          onTap: () => _editarFoto(context),
                        ),
                        const SizedBox(height: 14),
                        Text(nombre, style: t.titulo),
                        const SizedBox(height: 4),
                        Text(correo, style: t.subtituloTenue),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    decoration: BoxDecoration(
                      color: t.campoFondo,
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        FilaPerfil(
                          etiqueta: l10n.nombreVisible,
                          valor: nombre,
                          onTap: () => context.push('/perfil/nombre'),
                        ),
                        FilaPerfil(
                          etiqueta: l10n.correoElectronicoLabel,
                          valor: correo,
                          onTap: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                SnackBar(content: Text(l10n.proximamente)),
                              ),
                        ),
                        FilaPerfil(
                          etiqueta: l10n.telefonoLabel,
                          valor: telefono,
                          onTap: () => context.push('/perfil/telefono'),
                        ),
                        FilaPerfil(
                          etiqueta: l10n.fechaNacimientoLabel,
                          valor: fecha,
                          onTap: () => context.push('/perfil/fecha-nacimiento'),
                        ),
                        FilaPerfil(
                          mostrarSeparador: false,
                          etiqueta: l10n.generoLabel,
                          valor: genero,
                          onTap: () => context.push('/perfil/genero'),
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

class _ItemBottomSheet extends StatelessWidget {
  const _ItemBottomSheet({
    required this.icono,
    required this.etiqueta,
    required this.onTap,
  });
  final String icono;
  final String etiqueta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: AppSizes.alturaControl,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            AppIcon(icono, size: 20, color: t.principal),
            const SizedBox(width: 14),
            Expanded(child: Text(etiqueta, style: t.campo)),
            AppIcon(AppIcons.flechaDerecha, size: 18, color: t.secundario),
          ],
        ),
      ),
    );
  }
}
