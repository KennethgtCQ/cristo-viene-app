import 'package:cv_app/data/services/preferencias_service.dart';
import 'package:cv_app/main.dart' show Arranque;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final tema in ['oscuro', 'claro', 'sistema']) {
    testWidgets('Primera carga sin DEBUG con tema $tema', (tester) async {
      SharedPreferences.setMockInitialValues({'tema': tema});
      final plataforma = tester.platformDispatcher;
      plataforma.platformBrightnessTestValue =
          tema == 'oscuro' ? Brightness.light : Brightness.dark;
      addTearDown(plataforma.clearPlatformBrightnessTestValue);
      final prefs = await PreferenciasService.cargar();
      await tester.pumpWidget(Arranque(preferencias: prefs));
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.debugShowCheckedModeBanner, isFalse);
      final context = tester.element(find.byType(Scaffold));
      expect(
        Theme.of(context).brightness,
        tema == 'claro' ? Brightness.light : Brightness.dark,
      );
    });
  }
}
