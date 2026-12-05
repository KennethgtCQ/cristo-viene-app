import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_button.dart';
import 'package:cv_app/core/widgets/app_text_field.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/auth/views/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('El login centra sus controles y permite desplazarse', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    Future<void> mostrar(Size size) async {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(AuthRepositoryMock()),
          child: MaterialApp(
            theme: AppTheme.claro(null),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final ancho in [1440.0, 768.0, 393.0, 320.0]) {
      await mostrar(Size(ancho, ancho == 320 ? 480 : 900));
      final correo = tester.getRect(find.byType(AppTextField).first);
      final ingresar = tester.getRect(find.byType(AppButton).first);
      final anchoEsperado = ancho > 514 ? 440 : ancho - (ancho < 360 ? 32 : 74);
      expect(correo.width, anchoEsperado);
      expect(ingresar.width, anchoEsperado);
      expect(correo.center.dx, ancho / 2);
      expect(tester.takeException(), isNull);
    }

    final ultimoBoton = find.byType(AppButton).last;
    await tester.ensureVisible(ultimoBoton);
    await tester.pumpAndSettle();
    expect(ultimoBoton.hitTestable(), findsOneWidget);
  });
}
