import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_imagen.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/boletin/views/boletin_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class _Boletin extends ContenidoRepositoryMock {
  @override
  Future<Pagina<Publicacion>> paginaBoletin() async => Pagina([
    for (var i = 1; i <= 3; i++)
      Publicacion(
        id: '$i',
        categoria: 'Iglesia',
        titulo: 'Publicación $i',
        resumen: 'Resumen de la publicación $i',
        cuerpo: '',
        fecha: DateTime(2026, 10, 5 - i),
        autor: 'Boletín',
      ),
  ]);
}

void main() {
  for (final ancho in [320.0, 393.0, 1280.0]) {
    testWidgets('El Boletín adapta el diseño a un ancho de $ancho', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(ancho, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(
        initialLocation: '/boletin',
        routes: [
          GoRoute(
            path: '/boletin',
            builder: (_, _) => const BoletinScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, estado) => Scaffold(
                  body: Text('Detalle ${estado.pathParameters['id']}'),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        Provider<ContenidoRepository>.value(
          value: _Boletin(),
          child: MaterialApp.router(
            theme: ancho == 393 ? AppTheme.oscuro(null) : AppTheme.claro(null),
            routerConfig: router,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Boletín')).dx, closeTo(ancho / 2, 1));
      final pagina = find.byType(PageView);
      expect(tester.getSize(pagina).height, 314);
      final portada = find
          .descendant(of: pagina, matching: find.byType(AppImagen))
          .first;
      expect(tester.getSize(portada).height, 310);
      if (ancho == 393) expect(tester.getSize(portada).width, closeTo(313, 1));
      final fecha = find.descendant(
        of: pagina,
        matching: find.text(
          DateFormat.yMMMd('es').format(DateTime(2026, 10, 4)),
        ),
      );
      expect(tester.widget<Text>(fecha).textAlign, TextAlign.end);
      expect(
        tester.getTopRight(fecha).dx,
        closeTo(tester.getTopRight(portada).dx - 20, 1),
      );
      expect(find.text('Lo más reciente'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.descendant(of: pagina, matching: find.text('Publicación 1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detalle 1'), findsOneWidget);
    });
  }
}
