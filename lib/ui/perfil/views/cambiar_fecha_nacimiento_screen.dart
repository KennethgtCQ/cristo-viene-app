import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../auth/widgets/texto_error_auth.dart';

class CambiarFechaNacimientoScreen extends StatefulWidget {
  const CambiarFechaNacimientoScreen({super.key});

  @override
  State<CambiarFechaNacimientoScreen> createState() => _CambiarFechaNacimientoScreenState();
}

class _CambiarFechaNacimientoScreenState extends State<CambiarFechaNacimientoScreen> {
  DateTime? _fecha;

  @override
  void initState() {
    super.initState();
    _fecha = context.read<AuthViewModel>().usuario?.fechaNacimiento;
  }

  Future<void> _elegir() async {
    final ahora = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha ?? DateTime(ahora.year - 25, 1, 1),
      firstDate: DateTime(1900),
      lastDate: ahora,
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    if (_fecha == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await context.read<AuthViewModel>().actualizarFechaNacimiento(_fecha!);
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
    final locale = Localizations.localeOf(context).toString();
    final texto = _fecha == null ? l10n.fechaNacimiento : DateFormat.yMMMMd(locale).format(_fecha!);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(titulo: l10n.cambiarFechaNacimiento, onAtras: () => context.canPop() ? context.pop() : context.go('/perfil/editar')),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.paddingPantalla, 24, AppSizes.paddingPantalla, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Material(
                      color: t.campoFondo,
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _elegir,
                        child: Container(
                          height: AppSizes.alturaControl,
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          child: Row(
                            children: [
                              Expanded(child: Text(texto, style: _fecha == null ? t.placeholder : t.campo)),
                              RotatedBox(quarterTurns: 1, child: AppIcon(AppIcons.flechaDerecha, size: 20, color: t.secundario)),
                            ],
                          ),
                        ),
                      ),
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
