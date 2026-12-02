import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

Future<String?> editarCampo(
  BuildContext context,
  String titulo,
  String anterior,
) {
  var valor = anterior;
  final l = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: TextFormField(
        initialValue: anterior,
        autofocus: true,
        onChanged: (v) => valor = v,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, valor.trim()),
          child: Text(l.guardar),
        ),
      ],
    ),
  );
}
