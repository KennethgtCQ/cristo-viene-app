import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/contenido_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/auth/view_models/auth_view_model.dart';
import '../constants/app_icons.dart';
import 'app_icon.dart';

enum _EstadoCampana { alDia, pendiente }

/// Todas las campanas de la cuenta comparten la misma consulta.
class AvisosDeSesion extends StatelessWidget {
  const AvisosDeSesion({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthViewModel, String?>(
      (vm) => vm.usuario?.idUsuario,
    );
    return StreamProvider<_EstadoCampana>(
      key: ValueKey(uid),
      initialData: _EstadoCampana.alDia,
      create: (ctx) => uid == null
          ? const Stream.empty()
          : ctx.read<ContenidoRepository>().hayAvisosSinLeer().map(
              (hay) => hay ? _EstadoCampana.pendiente : _EstadoCampana.alDia,
            ),
      catchError: (_, error) {
        debugPrint(
          'Error al consultar avisos pendientes: ${error.runtimeType}',
        );
        return _EstadoCampana.alDia;
      },
      child: child,
    );
  }
}

class CampanaNotificaciones extends StatelessWidget {
  const CampanaNotificaciones({
    super.key,
    required this.color,
    this.tamano = 24,
  });

  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pendientes =
        context.watch<_EstadoCampana?>() == _EstadoCampana.pendiente;
    return IconButton(
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      tooltip: pendientes ? l.notificacionesSinLeer : l.notificacionesTitulo,
      onPressed: () => context.push('/notificaciones'),
      icon: Badge(
        isLabelVisible: pendientes,
        backgroundColor: const Color(0xFFFF3B30),
        smallSize: 9,
        child: AppIcon(AppIcons.campana, size: tamano, color: color),
      ),
    );
  }
}
