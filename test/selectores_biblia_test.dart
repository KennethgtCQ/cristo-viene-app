import 'package:cv_app/ui/biblia/widgets/selectores_biblia.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('El libro actual y otro libro despliegan sus propios capítulos', (
    tester,
  ) async {
    Pasaje? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              child: const Text('Abrir'),
              onPressed: () async {
                resultado = await showModalBottomSheet<Pasaje>(
                  context: context,
                  builder: (_) => const SelectorLibros(
                    libros: [
                      (nombre: 'Juan', capitulos: [[], [], []]),
                      (nombre: 'Hechos', capitulos: [[], []]),
                    ],
                    actual: (libro: 0, cap: 1),
                    recientes: [],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    await tester.tap(find.text('Juan'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Hechos'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(resultado, (libro: 1, cap: 1));
  });
}
