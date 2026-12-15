import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_agregar.dart';
import 'package:cv_app/data/models/familia.dart';
import 'package:cv_app/data/repositories/familia_repository.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/configuracion/views/miembros_familia_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Familia extends Fake implements FamiliaRepository {
  @override
  Future<List<MiembroFamilia>> miembros() async => [];
}

void main() {
  testWidgets('La cabecera de familia mantiene alineados título y botón', (
    tester,
  ) async {
    final fuente = FontLoader('Aller')
      ..addFont(rootBundle.load('lib/fonts/Aller_Std_Bd.ttf'));
    await fuente.load();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final ancho in [425.0, 390.0, 320.0]) {
      tester.view.physicalSize = Size(ancho, 730);
      await tester.pumpWidget(
        Provider<FamiliaRepository>(
          create: (_) => _Familia(),
          child: MaterialApp(
            theme: AppTheme.oscuro(null),
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const MiembrosFamiliaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final titulo = tester.getRect(find.text('Miembros de la familia'));
      final boton = tester.getRect(find.byType(AppAgregar));
      final fondo = find.descendant(
        of: find.byType(AppAgregar),
        matching: find.byType(Material),
      );
      expect(tester.getSize(fondo), const Size.square(42));
      expect(boton.size, const Size.square(48));
      expect(boton.center.dy, titulo.center.dy);
      if (ancho >= 390) expect(titulo.height, lessThan(35));
      expect(tester.takeException(), isNull);
    }
  });
}
