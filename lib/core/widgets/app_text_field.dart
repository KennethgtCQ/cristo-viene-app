import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_icons.dart';
import '../constants/app_sizes.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';

/// Campo de texto con placeholder, icono opcional y radio 15.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.hint,
    this.controller,
    this.mostrarEtiqueta = false,
    this.icono,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
  });

  final String hint;
  final bool mostrarEtiqueta;
  final TextEditingController? controller;
  final String? icono;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.obscureText && !_visible,
      enableSuggestions: !widget.obscureText,
      autocorrect: !widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      style: t.campo,
      cursorColor: t.acento,
      decoration: InputDecoration(
        hintText: widget.hint,
        labelText: widget.mostrarEtiqueta ? widget.hint : null,
        constraints: const BoxConstraints(minHeight: AppSizes.alturaControl),
        contentPadding: EdgeInsets.fromLTRB(
          widget.icono == null ? 26 : 0,
          15,
          15,
          15,
        ),
        prefixIcon: widget.icono == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: 15, end: 8),
                child: AppIcon(widget.icono!, size: 18, color: t.secundario),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: widget.obscureText
            ? IconButton(
                tooltip: _visible
                    ? AppLocalizations.of(context).ocultarContrasena
                    : AppLocalizations.of(context).mostrarContrasena,
                onPressed: () => setState(() => _visible = !_visible),
                icon: AppIcon(
                  _visible ? AppIcons.ocultar : AppIcons.mostrar,
                  size: 24,
                  color: t.secundario,
                ),
              )
            : widget.suffix,
      ),
    );
  }
}
