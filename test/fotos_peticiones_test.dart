import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/foto_autor.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/oraciones/views/oraciones_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Peticiones extends ContenidoRepositoryMock {
  @override
  Future<Pagina<Peticion>> paginaOraciones() async => Pagina([
    for (final anonima in [false, true])
      Peticion(
        id: 'prueba-$anonima',
        autor: 'Ana',
        autorFotoUrl: 'https://example.test/$anonima.jpg',
        anonima: anonima,
        texto: 'Petición',
        fecha: DateTime.now(),
        oraciones: 0,
        comentarios: 0,
      ),
  ]);
}

void main() {
  testWidgets('Solo las peticiones identificadas cargan la foto del autor', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Provider<ContenidoRepository>.value(
        value: _Peticiones(),
        child: MaterialApp(
          theme: AppTheme.claro(null),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OracionesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    final fotos = tester.widgetList<FotoAutor>(find.byType(FotoAutor));
    expect(fotos.map((f) => f.url), ['https://example.test/false.jpg', '']);
    expect(find.text('Ana'), findsOneWidget);
  });
}
