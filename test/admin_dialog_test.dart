import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_text_field.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/admin/widgets/admin_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('El diálogo adapta su ancho y mantiene las acciones centradas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);
    var guardado = false;

    for (final ancho in [1280.0, 320.0]) {
      tester.view.physicalSize = Size(ancho, 620);
      tester.view.viewInsets = FakeViewPadding(bottom: ancho == 320 ? 220 : 0);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.claro(null),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AdminDialog(
              title: 'Editar evento',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 5; i++) AppTextField(hint: 'Campo $i'),
                ],
              ),
              onSave: () => guardado = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dialogo = tester.getRect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byWidgetPredicate(
            (widget) => widget is Material && widget.type == MaterialType.card,
          ),
        ),
      );
      final cancelar = tester.getRect(find.byType(OutlinedButton));
      final guardar = tester.getRect(find.byType(FilledButton));
      expect(dialogo.width, ancho == 320 ? 288 : 560);
      if (ancho == 320) {
        expect(cancelar.center.dx, closeTo(dialogo.center.dx, 1));
        expect(guardar.center.dx, closeTo(dialogo.center.dx, 1));
        expect(guardar.top, greaterThan(cancelar.bottom));
      } else {
        expect(
          (cancelar.left + guardar.right) / 2,
          closeTo(dialogo.center.dx, 1),
        );
        expect(guardar.center.dy, cancelar.center.dy);
      }
      expect(guardar.height, greaterThanOrEqualTo(48));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .style
            .fontFamily,
        'Aller',
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Editar evento')))
            .style
            .fontFamily,
        'Aller',
      );
      await tester.tap(find.byType(FilledButton));
      expect(guardado, isTrue);
      guardado = false;
      expect(tester.takeException(), isNull);
    }
  });
}
