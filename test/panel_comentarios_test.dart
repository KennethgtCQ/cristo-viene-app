import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/foto_autor.dart';
import 'package:cv_app/core/widgets/panel_comentarios.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final coleccion in ['boletin', 'peticionesOracion']) {
    testWidgets('$coleccion conserva el hilo al reabrir los comentarios', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = ContenidoRepositoryMock();
      var enviados = 0;
      Future<void> abrir(int clave) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: coleccion == 'boletin'
                ? AppTheme.claro(null)
                : AppTheme.oscuro(null),
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: PanelComentarios(
                key: ValueKey(clave),
                repo: repo,
                uid: 'mock',
                nombre: 'Ana Sol',
                fotoUrl: 'https://example.test/ana.jpg',
                coleccion: coleccion,
                id: 'ejemplo',
                alEnviar: () => enviados++,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> publicar(String mensaje) async {
        await tester.enterText(find.byType(TextField), mensaje);
        await tester.pump();
        await tester.tap(find.byTooltip('Enviar'));
        await tester.pumpAndSettle();
      }

      await abrir(1);
      expect(find.text('Sé el primero en comentar.'), findsOneWidget);
      await publicar('Mensaje inicial');
      await tester.tap(find.text('Responder'));
      await tester.pumpAndSettle();
      expect(find.text('Respondiendo a Usuario'), findsOneWidget);
      await publicar('Gracias');
      expect(find.text('Ocultar 1 respuesta'), findsOneWidget);
      expect(enviados, 2);
      await abrir(2);
      await tester.tap(find.text('Ver 1 respuesta'));
      await tester.pumpAndSettle();
      expect(find.text('@Usuario Gracias', findRichText: true), findsOneWidget);
      expect(find.text('Responder'), findsNWidgets(2));
      final fotos = tester.widgetList<FotoAutor>(find.byType(FotoAutor));
      expect(fotos.map((f) => f.tamano), [36, 28, 40]);
      expect(
        fotos.every((f) => f.url == 'https://example.test/ana.jpg'),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
