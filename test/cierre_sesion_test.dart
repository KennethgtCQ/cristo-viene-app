import 'package:cv_app/config/routes.dart';
import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/usuario.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/preferencias_repository.dart';
import 'package:cv_app/data/services/preferencias_service.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/auth/views/bienvenida_screen.dart';
import 'package:cv_app/ui/perfil/view_models/preferencias_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repositorio extends AuthRepositoryMock {
  int cierres = 0;

  @override
  Stream<Usuario?> get estadoUsuario => Stream.value(
    Usuario(
      idUsuario: 'admin',
      nombre: 'Ana',
      primerApellido: 'Ruiz',
      correoElectronico: 'ana@example.test',
      idRol: 'admin',
      genero: Genero.mujer,
      fechaNacimiento: DateTime(1980),
    ),
  );

  @override
  Future<void> logout() async {
    cierres++;
  }
}

void main() {
  testWidgets('Más permite cancelar y confirmar el cierre de sesión', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferenciasService.cargar();
    final repo = _Repositorio();
    final auth = AuthViewModel(repo);
    await tester.pump();
    final router = crearRouter(auth)..go('/mas');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) =>
                PreferenciasViewModel(PreferenciasRepositoryImpl(prefs)),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.claro(null),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> abrir() async {
      final salir = find.text('Cerrar sesión');
      await tester.ensureVisible(salir);
      await tester.tap(salir);
      await tester.pumpAndSettle();
    }

    await abrir();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(repo.cierres, 0);
    expect(auth.autenticado, isTrue);
    await abrir();
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(repo.cierres, 1);
    expect(auth.autenticado, isFalse);
    router.go('/mas');
    await tester.pumpAndSettle();
    expect(find.byType(BienvenidaScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    auth.dispose();
  });
}
