import 'dart:async';

import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_button.dart';
import 'package:cv_app/core/widgets/app_carga.dart';
import 'package:cv_app/core/widgets/app_logo.dart';
import 'package:cv_app/core/widgets/esqueleto.dart';
import 'package:cv_app/core/widgets/lista_paginada.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('El botón usa el indicador circular y la pantalla usa el logo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro(null),
        home: Scaffold(
          body: AppButton(
            texto: 'Ingresar',
            cargando: true,
            onPressed: () => fail('Botón ocupado'),
          ),
        ),
      ),
    );
    expect(find.byType(AppLogo), findsNothing);
    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size.square(22),
    );
    await tester.tap(find.byType(AppButton));
    await tester.pumpWidget(const MaterialApp(home: AppCarga.pantalla()));
    expect(find.byType(AppLogo), findsOneWidget);
  });

  testWidgets(
    'Al paginar se conserva la primera tarjeta y solo se agrega un esqueleto',
    (tester) async {
      final primera = Completer<Pagina<String>>();
      final segunda = Completer<Pagina<String>>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.oscuro(null),
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: ListaPaginada<String>(
                esqueleto: const EsqueletoLista(TipoTarjeta.predica),
                primera: () => primera.future,
                id: (id) => id,
                builder: (_, items, pie) => ListView(
                  children: [for (final item in items) Text(item), pie],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(EsqueletoLista), findsOneWidget);
      expect(find.byType(AppCarga), findsNothing);
      primera.complete(Pagina(['A'], () => segunda.future));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byType(TextButton));
      await tester.pump();
      expect(find.text('A'), findsOneWidget);
      expect(find.byType(EsqueletoTarjeta), findsOneWidget);
      segunda.complete(const Pagina(['B']));
      await tester.pump();
      await tester.pump();
      expect(find.text('B'), findsOneWidget);
      expect(find.byType(EsqueletoTarjeta), findsNothing);
    },
  );
}
