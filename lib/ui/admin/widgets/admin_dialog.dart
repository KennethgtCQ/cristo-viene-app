import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';

class AdminDialog extends StatelessWidget {
  const AdminDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onSave,
    this.onCancel,
  });

  final String title;
  final Widget content;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radio),
    );

    return AlertDialog(
      constraints: const BoxConstraints.tightFor(width: 560),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radio),
      ),
      backgroundColor: tokens.fondo,
      scrollable: true,
      title: Text(title),
      titleTextStyle: tokens.subtitulo,
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      content: content,
      contentTextStyle: tokens.campo,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actionsOverflowButtonSpacing: 8,
      actionsPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: tokens.principal,
            minimumSize: const Size(112, 48),
            side: BorderSide(color: tokens.divisor),
            shape: buttonShape,
            textStyle: tokens.cerrar,
          ),
          onPressed: onCancel ?? () => Navigator.pop(context),
          child: Text(l10n.cancelar),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(112, 48),
            shape: buttonShape,
            textStyle: tokens.accionPrincipal,
          ),
          onPressed: onSave,
          child: Text(l10n.guardar),
        ),
      ],
    );
  }
}
