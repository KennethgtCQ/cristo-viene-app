import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/predicas/views/predica_detalle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'El reproductor compacto espera la pista antes de habilitar el progreso',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.oscuro(null),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PredicaDetalleScreen(
            predica: Predica(
              id: 'lista/pista',
              serie: 'Emociones sujetas a Dios',
              titulo: 'Emociones sujetas a Dios 05',
              autor: 'Pastor Esteban Obando',
              minutos: 42,
              fecha: DateTime(2026),
              permalink: 'https://soundcloud.com/cristovienecr',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0:00'), findsOneWidget);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      await tester.ensureVisible(find.text('1×'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1×'));
      await tester.pumpAndSettle();
      expect(find.text('1.25×'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
