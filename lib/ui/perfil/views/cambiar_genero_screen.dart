import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_opcion_radio.dart';
import '../../../data/models/usuario.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/widgets/texto_error_auth.dart';

class CambiarGeneroScreen extends StatefulWidget {
  const CambiarGeneroScreen({super.key});

  @override
  State<CambiarGeneroScreen> createState() => _CambiarGeneroScreenState();
}

class _CambiarGeneroScreenState extends State<CambiarGeneroScreen> {
  Genero? _genero;

  @override
  void initState() {
    super.initState();
    _genero = context.read<AuthViewModel>().usuario?.genero;
  }

  Future<void> _guardar() async {
    if (_genero == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await context.read<AuthViewModel>().actualizarGenero(_genero!.id);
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
            AppEncabezado(titulo: l10n.seleccionarGenero, onAtras: () => context.canPop() ? context.pop() : context.go('/perfil/editar')),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.paddingPantalla, 24, AppSizes.paddingPantalla, 24),
                child: Column(
                  children: [
                    AppOpcionRadio(
                      mostrarFondo: false,
                      texto: l10n.hombre,
                      seleccionada: _genero == Genero.hombre,
                      onTap: () => setState(() => _genero = Genero.hombre),
                    ),
                    const SizedBox(height: 12),
                    AppOpcionRadio(
                      mostrarFondo: false,
                      texto: l10n.mujer,
                      seleccionada: _genero == Genero.mujer,
                      onTap: () => setState(() => _genero = Genero.mujer),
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
