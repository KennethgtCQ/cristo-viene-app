import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_text_field.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Cada contraseña conserva su valor y visibilidad independiente', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro(null),
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: Column(
            children: [
              AppTextField(hint: 'Contraseña', obscureText: true),
              AppTextField(hint: 'Confirmar', obscureText: true),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final campos = find.byType(EditableText);
    EditableText campo(int index) => tester.widget(campos.at(index));
    expect(campo(0).obscureText, isTrue);
    await tester.enterText(campos.first, 'ejemplo');
    await tester.tap(find.byTooltip('Mostrar contraseña').first);
    await tester.pumpAndSettle();
    expect(campo(0).obscureText, isFalse);
    expect(campo(1).obscureText, isTrue);
    await tester.tap(find.byTooltip('Ocultar contraseña'));
    await tester.pumpAndSettle();
    expect(campo(0).obscureText, isTrue);
    expect(campo(0).controller.text, 'ejemplo');
  });
}
