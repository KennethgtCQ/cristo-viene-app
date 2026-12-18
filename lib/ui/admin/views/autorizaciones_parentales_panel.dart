import '../../../core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/admin_registro.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../l10n/app_localizations.dart';

class AutorizacionesParentalesPanel extends StatefulWidget {
  const AutorizacionesParentalesPanel({super.key});

  @override
  State<AutorizacionesParentalesPanel> createState() =>
      _AutorizacionesParentalesPanelState();
}

class _AutorizacionesParentalesPanelState
    extends State<AutorizacionesParentalesPanel> {
  late Future<List<AdminRegistro>> _pendientes;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _pendientes = context.read<AdminRepository>().autorizacionesParentales();
  }

  void _recargar() {
    setState(() {
      _pendientes = context.read<AdminRepository>().autorizacionesParentales();
    });
  }

  Future<void> _resolver(AdminRegistro solicitud) async {
    final l10n = AppLocalizations.of(context);
    final (aprobar, metodo) =
        await showDialog<(bool, String?)>(
          context: context,
          builder: (ctx) => AlertDialog(
            scrollable: true,
            title: Text(l10n.registroVerificarResponsable),
            content: Text(l10n.registroVerificarInstruccion),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancelar),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, (false, null)),
                child: Text(l10n.rechazar),
              ),
              FilledButton.tonal(
                onPressed: () => Navigator.pop(ctx, (true, 'presencial')),
                child: Text(l10n.registroAprobarPresencial),
              ),
              FilledButton.tonal(
                onPressed: () =>
                    Navigator.pop(ctx, (true, 'contacto verificado')),
                child: Text(l10n.registroAprobarContacto),
              ),
            ],
          ),
        ) ??
        (null, null);
    if (!mounted || aprobar == null) return;
    final repo = context.read<AdminRepository>();
    setState(() => _guardando = true);
    try {
      await repo.revisarAutorizacionParental(
        solicitud,
        aprobar: aprobar,
        metodo: metodo,
      );
      if (mounted) _recargar();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.registroErrorRevision)));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<AdminRegistro>>(
      future: _pendientes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: AppCarga());
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: _recargar,
              child: Text(l10n.reintentar),
            ),
          );
        }
        final pendientes = snapshot.data ?? const <AdminRegistro>[];
        return ListView(
          children: [
            if (pendientes.isEmpty) Text(l10n.registroSinAutorizaciones),
            for (final solicitud in pendientes)
              Card(
                child: ListTile(
                  title: Text(solicitud.texto('correoAdolescente')),
                  subtitle: Text(
                    '${solicitud.texto('nombreResponsable')} · ${solicitud.texto('relacion')}\n${solicitud.texto('correoResponsable')}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_guardando,
                  onTap: () => _resolver(solicitud),
                ),
              ),
          ],
        );
      },
    );
  }
}
