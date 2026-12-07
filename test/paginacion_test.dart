import 'package:cv_app/core/widgets/lista_paginada.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Conserva la página al reintentar y combina IDs repetidos', (
    tester,
  ) async {
    var intentos = 0;
    Future<Pagina<String>> siguiente() async {
      if (++intentos == 1) throw StateError('sin conexión');
      return const Pagina(['uno', 'dos']);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListaPaginada<String>(
            primera: () async => Pagina(['uno'], siguiente),
            id: (s) => s,
            builder: (context, items, pie) =>
                ListView(children: [for (final i in items) Text(i), pie]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cargar más'));
    await tester.pumpAndSettle();
    expect(find.text('uno'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('uno'), findsOneWidget);
    expect(find.text('dos'), findsOneWidget);
    expect(find.text('Cargar más'), findsNothing);
  });
}
