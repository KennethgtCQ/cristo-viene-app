import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/fila_toggle.dart';

class NotificacionesConfigScreen extends StatefulWidget {
  const NotificacionesConfigScreen({super.key});

  @override
  State<NotificacionesConfigScreen> createState() => _NotificacionesConfigScreenState();
}

class _NotificacionesConfigScreenState extends State<NotificacionesConfigScreen> {
  bool _generales = true;
  bool _eventos = false;
  bool _noticias = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.notificaciones,
              onAtras: () => context.canPop() ? context.pop() : context.go('/configuracion'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.paddingPantalla, 8, AppSizes.paddingPantalla, 16),
              child: Text(l10n.eligeNotificaciones, style: t.subtituloTenue),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingPantalla),
              child: Container(
                decoration: BoxDecoration(
                  color: t.campoFondo,
                  borderRadius: BorderRadius.circular(AppSizes.radio),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    FilaToggle(
                      titulo: l10n.notifGenerales,
                      descripcion: l10n.notifGeneralesDesc,
                      valor: _generales,
                      onChanged: (v) => setState(() => _generales = v),
                    ),
                    FilaToggle(
                      titulo: l10n.notifEventos,
                      descripcion: l10n.notifEventosDesc,
                      valor: _eventos,
                      onChanged: (v) => setState(() => _eventos = v),
                    ),
                    FilaToggle(
                      titulo: l10n.notifNoticias,
                      descripcion: l10n.notifNoticiasDesc,
                      valor: _noticias,
                      onChanged: (v) => setState(() => _noticias = v),
                    ),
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
