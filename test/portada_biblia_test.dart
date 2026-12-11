import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/services/biblia/biblia_service.dart';
import 'package:cv_app/ui/biblia/views/biblia_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BibliaLocal extends BibliaService {
  @override
  Future<void> iniciar() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  Future<List<Libro>> abrir(String id, {bool recordar = true}) async => const [
    (
      nombre: 'Génesis',
      capitulos: [
        [Verso(numero: 1, etiqueta: '1', texto: 'En el principio')],
      ],
    ),
  ];
}

void main() {
  testWidgets(
    'Entrar a Biblia muestra la portada y volver desde el lector la recupera',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.oscuro(null),
          home: BibliaScreen(soloLectura: true, servicio: _BibliaLocal()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Libros'), findsOneWidget);
      expect(find.text('NBLA'), findsNothing);
      await tester.tap(find.text('Génesis'));
      await tester.pumpAndSettle();
      expect(find.text('Génesis 1'), findsOneWidget);
      await tester.tap(find.text('NBLA'));
      await tester.pumpAndSettle();
      expect(find.text('Mis versiones'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Génesis 1'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Libros'), findsOneWidget);
      await tester.tap(find.text('Continuar lectura'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Libros'), findsOneWidget);
    },
  );
}
