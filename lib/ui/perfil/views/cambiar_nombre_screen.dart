import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/validadores.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/widgets/texto_error_auth.dart';

class CambiarNombreScreen extends StatefulWidget {
  const CambiarNombreScreen({super.key});

  @override
  State<CambiarNombreScreen> createState() => _CambiarNombreScreenState();
}

class _CambiarNombreScreenState extends State<CambiarNombreScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _primerApellido = TextEditingController();
  final _segundoApellido = TextEditingController();

  @override
  void initState() {
    super.initState();
    final usuario = context.read<AuthViewModel>().usuario;
    _nombre.text = usuario?.nombre ?? '';
    _primerApellido.text = usuario?.primerApellido ?? '';
    _segundoApellido.text = usuario?.segundoApellido ?? '';
  }

  @override
  void dispose() {
    _nombre.dispose();
    _primerApellido.dispose();
    _segundoApellido.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final auth = context.read<AuthViewModel>();
    if (auth.cargando || _formulario.currentState?.validate() != true) return;
    final l10n = AppLocalizations.of(context);
    final ok = await auth.actualizarNombre(
      _nombre.text.trim(),
      _primerApellido.text.trim(),
      _segundoApellido.text.trim(),
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cambioGuardado)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.cambiarNombreVisible,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/perfil/editar'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingPantalla),
                child: Form(
                  key: _formulario,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (control, etiqueta, opcional) in [
                        (_nombre, l10n.nombre, false),
                        (_primerApellido, l10n.primerApellido, false),
                        (_segundoApellido, l10n.segundoApellido, true),
                      ]) ...[
                        AppTextField(
                          hint: etiqueta,
                          mostrarEtiqueta: true,
                          controller: control,
                          textInputAction: opcional
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onSubmitted: opcional ? (_) => _guardar() : null,
                          validator: (valor) {
                            final texto = valor?.trim() ?? '';
                            if (opcional && texto.isEmpty) return null;
                            return esNombreValido(texto)
                                ? null
                                : l10n.errCampoRequerido;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(l10n.nombreSePuedeCambiar, style: t.lugar),
                      if (auth.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            textoErrorAuth(l10n, auth.error!),
                            style: t.errorTexto,
                          ),
                        ),
                      const SizedBox(height: 24),
                      AppButton(
                        texto: l10n.guardar,
                        cargando: auth.cargando,
                        onPressed: _guardar,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
