import 'package:cv_app/core/widgets/campana_notificaciones.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Avisos extends ContenidoRepositoryMock {
  int consultas = 0;

  @override
  Stream<bool> hayAvisosSinLeer() {
    consultas++;
    return super.hayAvisosSinLeer();
  }
}

void main() {
  testWidgets('Las campanas comparten un punto hasta leer el ultimo aviso', (
    tester,
  ) async {
    final repo = _Avisos();
    final auth = AuthRepositoryMock();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ContenidoRepository>.value(value: repo),
          ChangeNotifierProvider(create: (_) => AuthViewModel(auth)),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AvisosDeSesion(
            child: Scaffold(
              body: Row(
                children: [
                  CampanaNotificaciones(color: Colors.white, tamano: 26),
                  CampanaNotificaciones(color: Colors.black),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.consultas, 0);
    final ingreso = auth.login('usuario@dev.local', 'Prueba123!');
    await tester.pump(const Duration(milliseconds: 450));
    await ingreso;
    await tester.pumpAndSettle();
    final pendientes = find.byTooltip('Notificaciones sin leer');
    expect(pendientes, findsNWidgets(2));
    for (final badge in tester.widgetList<Badge>(find.byType(Badge))) {
      expect(badge.label, isNull);
      expect(badge.isLabelVisible, isTrue);
      expect(badge.backgroundColor, const Color(0xFFFF3B30));
    }
    final avisos = await repo.notificaciones();
    for (final aviso in avisos.take(avisos.length - 1)) {
      await repo.leerAviso(aviso.id);
    }
    await tester.pumpAndSettle();
    expect(pendientes, findsNWidgets(2));
    await repo.leerAviso(avisos.last.id);
    await tester.pumpAndSettle();
    expect(pendientes, findsNothing);
    expect(find.byTooltip('Notificaciones'), findsNWidgets(2));
    expect(repo.consultas, 1);
  });
}
