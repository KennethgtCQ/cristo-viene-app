import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../widgets/avatar_perfil.dart';
import '../widgets/item_menu_mas.dart';

class MasScreen extends StatelessWidget {
  const MasScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => Dialog(
        backgroundColor: t.tarjetaFondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radio),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.cerrarSesionTitulo,
                style: t.subtitulo.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.cerrarSesionDesc,
                style: t.descripcion,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AppButton(
                texto: l10n.aceptar,
                onPressed: () => Navigator.of(dialogo).pop(true),
              ),
              const SizedBox(height: 10),
              AppButton(
                texto: l10n.cancelar,
                tipo: AppButtonTipo.cerrar,
                onPressed: () => Navigator.of(dialogo).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmar == true && context.mounted) {
      await context.read<AuthViewModel>().logout();
    }
  }

  Future<void> _infoApp(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.tarjetaFondo,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radio),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.informacion,
              style: t.subtitulo.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: t.campoFondo,
                borderRadius: BorderRadius.circular(AppSizes.radio),
              ),
              child: Column(
                children: [
                  _ItemInfo(
                    etiqueta: l10n.politicasPrivacidad,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/legal/privacidad');
                    },
                  ),
                  Divider(color: t.divisor, height: 1),
                  _ItemInfo(
                    etiqueta: l10n.terminosCondiciones,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/legal/terminos');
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
    final nombre = usuario?.nombreCompleto ?? '';
    final correo = usuario?.correoElectronico ?? '';
    final fotoUrl = usuario?.fotoUrl ?? '';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingPantalla,
          32,
          AppSizes.paddingPantalla,
          32,
        ),
        children: [
          // Cabecera con avatar y datos
          Center(
            child: Column(
              children: [
                AvatarPerfil(nombre: nombre, fotoUrl: fotoUrl, radio: 44),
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
                if (usuario?.esLider == true)
                  ItemMenuMas(
                    icono: AppIcons.grupo,
                    etiqueta: l10n.panelLider,
                    onTap: () => context.push('/lider'),
                  ),
                if (usuario?.esEditor == true)
                  ItemMenuMas(
                    icono: AppIcons.boletin,
                    etiqueta: l10n.panelEditor,
                    onTap: () => context.push('/editor'),
                  ),
                if (usuario?.esAdmin == true)
                  ItemMenuMas(
                    icono: AppIcons.buscar,
                    etiqueta: l10n.adminPanel,
                    onTap: () => context.push('/admin'),
                  ),
                ItemMenuMas(
                  icono: AppIcons.perfil,
                  etiqueta: l10n.miPerfil,
                  onTap: () => context.push('/perfil/editar'),
                ),
                ItemMenuMas(
                  icono: AppIcons.manos,
                  etiqueta: l10n.misPeticionesOracion,
                  onTap: () => context.push('/oraciones/mias'),
                ),
                ItemMenuMas(
                  icono: AppIcons.configuracion,
                  etiqueta: l10n.configuracion,
                  onTap: () => context.push('/configuracion'),
                ),
                ItemMenuMas(
                  icono: AppIcons.ayuda,
                  etiqueta: l10n.ayuda,
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.proximamente))),
                ),
                ItemMenuMas(
                  icono: AppIcons.salir,
                  mostrarSeparador: false,
                  etiqueta: l10n.cerrarSesion,
                  onTap: () => _cerrarSesion(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.otrasOpciones, style: t.lugar),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: t.campoFondo,
              borderRadius: BorderRadius.circular(AppSizes.radio),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ItemMenuMas(
              icono: AppIcons.informacion,
              mostrarSeparador: false,
              etiqueta: l10n.informacionApp,
              onTap: () => _infoApp(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemInfo extends StatelessWidget {
  const _ItemInfo({required this.etiqueta, required this.onTap});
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
            Expanded(child: Text(etiqueta, style: t.campo)),
            Icon(Icons.chevron_right, size: 18, color: t.secundario),
          ],
        ),
      ),
    );
  }
}
