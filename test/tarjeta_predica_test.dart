import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/predicas/views/predicas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('La portada y el botón mantienen su tamaño con un título largo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro(null),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 272,
            child: TarjetaPredica(
              predica: Predica(
                id: '1',
                serie: 'Ultra secreto: La vida oculta delante de Dios',
                titulo: 'Un título largo que necesita varias líneas',
                minutos: 41,
                fecha: DateTime(2026),
                permalink: 'https://soundcloud.com/cristovienecr',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ClipRRect)), const Size.square(72));
    final circulo = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == const Color(0xFF606060),
    );
    expect(tester.getSize(circulo), const Size.square(44));
    final play = find.descendant(
      of: circulo,
      matching: find.byType(SvgPicture),
    );
    expect(tester.getSize(play).height, 12);
  });
}
