import 'package:cv_app/data/models/admin_registro.dart';
import 'package:cv_app/data/repositories/admin_repository.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/admin/views/admin_panel_screen.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Datos extends Fake implements AdminRepository {
  @override
  Future<int> totalUsuarios() async => 128;

  @override
  Future<List<AdminRegistro>> publicacionesRevision() async => [
    const AdminRegistro(
      id: 'p',
      datos: {
        'titulo': 'Encuentro',
        'categoria': 'Boletín',
        'autorNombre': 'Ana',
      },
    ),
  ];

  @override
  Future<List<AdminRegistro>> eventos() async => [
    const AdminRegistro(
      id: 'e',
      datos: {'titulo': 'Retiro', 'lugar': 'Templo'},
    ),
  ];

  @override
  Future<Pagina<AdminRegistro>> paginaUsuarios() async => const Pagina([
    AdminRegistro(
      id: 'u',
      datos: {
        'nombre': 'Raquel',
        'correoElectronico': 'r@example.test',
        'idRol': 'editor',
      },
    ),
  ]);
}

void main() {
  for (final ancho in [1280.0, 390.0]) {
    testWidgets('Resumen, navegación y usuarios a ancho $ancho', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(ancho, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AdminRepository>(create: (_) => _Datos()),
            ChangeNotifierProvider(
              create: (_) => AuthViewModel(AuthRepositoryMock()),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const AdminPanelScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('128'), findsOneWidget);
      expect(find.text('Encuentro'), findsOneWidget);
      expect(find.text('Retiro'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (ancho < 800) {
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        expect(find.text('Salir'), findsOneWidget);
      }
      await tester.tap(find.widgetWithText(ListTile, 'Usuarios'));
      await tester.pumpAndSettle();
      expect(find.text('Raquel'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
