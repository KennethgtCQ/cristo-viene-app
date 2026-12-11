import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/auth_view_model.dart';

Future<void> confirmarCierreSesion(BuildContext context) async {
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
