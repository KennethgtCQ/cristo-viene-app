import 'package:flutter/material.dart';

import '../../data/models/catalogo_membresia.dart';
import '../../data/models/familia.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';

class SelectorDireccion extends StatelessWidget {
  const SelectorDireccion({
    super.key,
    required this.catalogo,
    required this.valor,
    required this.onChanged,
  });
  final CatalogoMembresia catalogo;
  final DireccionHogar valor;
  final ValueChanged<DireccionHogar> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cantones = catalogo.zonas[valor.provincia];
    Widget campo(
      String titulo,
      String hint,
      String actual,
      Iterable<String>? opciones,
      ValueChanged<String> cambiar,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$titulo:$actual'),
        initialValue: actual.isEmpty ? null : actual,
        isExpanded: true,
        menuMaxHeight: 360,
        decoration: InputDecoration(
          labelText: titulo,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          fillColor: context.tokens.campoFondo,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
        hint: Text(hint, overflow: TextOverflow.ellipsis),
        items: [
          for (final v in opciones ?? <String>[])
            DropdownMenuItem(
              value: v,
              child: Text(v, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: opciones == null
            ? null
            : (v) {
                if (v != null && v != actual) cambiar(v);
              },
      ),
    );
    return Column(
      children: [
        campo(
          l.provincia,
          l.elegirProvincia,
          valor.provincia,
          catalogo.zonas.keys,
          (p) => onChanged(DireccionHogar(provincia: p)),
        ),
        campo(
          l.canton,
          l.elegirCanton,
          valor.canton,
          cantones?.keys,
          (c) =>
              onChanged(DireccionHogar(provincia: valor.provincia, canton: c)),
        ),
        campo(
          l.distrito,
          l.elegirDistrito,
          valor.distrito,
          cantones?[valor.canton],
          (d) => onChanged(
            DireccionHogar(
              provincia: valor.provincia,
              canton: valor.canton,
              distrito: d,
            ),
          ),
        ),
      ],
    );
  }
}
