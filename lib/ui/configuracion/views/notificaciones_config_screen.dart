import '../../../core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/contenido_repository.dart';

import 'package:go_router/go_router.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/fila_toggle.dart';

class NotificacionesConfigScreen extends StatefulWidget {
  const NotificacionesConfigScreen({super.key});

  @override
  State<NotificacionesConfigScreen> createState() =>
      _NotificacionesConfigScreenState();
}

class _NotificacionesConfigScreenState
    extends State<NotificacionesConfigScreen> {
  late Future<Map<String, bool>> carga = context
      .read<ContenidoRepository>()
      .preferenciasAvisos();
  bool guardando = false;
  Future<void> guardar(
    String clave,
    bool valor,
    Map<String, bool> previas,
  ) async {
    if (guardando) return;
    setState(() => guardando = true);
    try {
      await context.read<ContenidoRepository>().guardarPreferenciaAviso(
        clave,
        valor,
      );
      if (mounted) {
        setState(() => carga = Future.value({...previas, clave: valor}));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).errorGuardarGestion),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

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
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                8,
                AppSizes.paddingPantalla,
                16,
              ),
              child: Text(l10n.eligeNotificaciones, style: t.subtituloTenue),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingPantalla,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: t.campoFondo,
                  borderRadius: BorderRadius.circular(AppSizes.radio),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FutureBuilder<Map<String, bool>>(
                  future: carga,
                  builder: (context, s) {
                    if (s.hasError) {
                      return TextButton(
                        onPressed: () => setState(
                          () => carga = context
                              .read<ContenidoRepository>()
                              .preferenciasAvisos(),
                        ),
                        child: Text(l10n.errorCargarGestion),
                      );
                    }
                    if (!s.hasData) return const AppCarga();
                    final prefs = s.data!;
                    return Column(
                      children: [
                        FilaToggle(
                          titulo: l10n.notifGenerales,
                          descripcion: l10n.notifGeneralesDesc,
                          valor: prefs['generales'] ?? true,
                          onChanged: guardando
                              ? null
                              : (v) => guardar('generales', v, prefs),
                        ),
                        FilaToggle(
                          titulo: l10n.notifEventos,
                          descripcion: l10n.notifEventosDesc,
                          valor: prefs['eventosYActividades'] ?? true,
                          onChanged: guardando
                              ? null
                              : (v) => guardar('eventosYActividades', v, prefs),
                        ),
                        FilaToggle(
                          mostrarSeparador: false,
                          titulo: l10n.notifNoticias,
                          descripcion: l10n.notifNoticiasDesc,
                          valor: prefs['noticiasYContenido'] ?? true,
                          onChanged: guardando
                              ? null
                              : (v) => guardar('noticiasYContenido', v, prefs),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
