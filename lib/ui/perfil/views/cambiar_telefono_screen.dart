import 'package:flutter/material.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/widgets/texto_error_auth.dart';

class CambiarTelefonoScreen extends StatefulWidget {
  const CambiarTelefonoScreen({super.key});

  @override
  State<CambiarTelefonoScreen> createState() => _CambiarTelefonoScreenState();
}

class _CambiarTelefonoScreenState extends State<CambiarTelefonoScreen> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final tel = context.read<AuthViewModel>().usuario?.telefono ?? '';
    _ctrl.text = tel;
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _guardar() async {
    final texto = _ctrl.text.trim();
    if (texto.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final ok = await context.read<AuthViewModel>().actualizarTelefono(texto);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cambioGuardado)));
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
            AppEncabezado(titulo: l10n.cambiarTelefono, onAtras: () => context.canPop() ? context.pop() : context.go('/perfil/editar')),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.paddingPantalla, 24, AppSizes.paddingPantalla, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      hint: '8888 3212',
                      controller: _ctrl,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      suffix: IconButton(icon: AppIcon(AppIcons.cerrar, size: 18, color: context.tokens.secundario), onPressed: () => _ctrl.clear()),
                      onSubmitted: (_) => _guardar(),
                    ),
                    if (auth.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(textoErrorAuth(l10n, auth.error!), style: t.errorTexto),
                      ),
                    const Spacer(),
                    AppButton(texto: l10n.guardar, cargando: auth.cargando, onPressed: _guardar),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
