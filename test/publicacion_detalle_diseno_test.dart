import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/app_imagen.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/boletin/views/publicacion_detalle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Boletin extends ContenidoRepositoryMock {
  static const parrafo = 'Esta es la primera parte del artículo.';

  @override
  Future<Publicacion?> publicacion(String id) async => Publicacion(
    id: id,
    categoria: 'Iglesia',
    titulo: 'Una publicación',
    resumen: '',
    cuerpo: List.filled(10, parrafo).join('\n\n'),
    fecha: DateTime(2026, 12, 1),
    autor: 'Ana Rojas',
    meGustas: 3,
    comentarios: 2,
  );
}

void main() {
  for (final ancho in [320.0, 1280.0]) {
    testWidgets('El detalle usa Aller Light y fija las acciones a $ancho px', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(ancho, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _Boletin();
      await repo.reaccionar('boletin', 'ejemplo', true);
      await tester.pumpWidget(
        Provider<ContenidoRepository>.value(
          value: repo,
          child: MaterialApp(
            theme: ancho == 320 ? AppTheme.oscuro(null) : AppTheme.claro(null),
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PublicacionDetalleScreen(id: 'ejemplo'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AppImagen).first).height, 345);
      expect(find.text('AR'), findsOneWidget);
      final cuerpo = tester.widget<Text>(find.text(_Boletin.parrafo).first);
      expect(cuerpo.style?.fontFamily, 'Aller');
      expect(cuerpo.style?.fontWeight, FontWeight.w300);
      final compartir = find.byTooltip('Compartir');
      final posicion = tester.getCenter(compartir);
      await tester.drag(find.byType(ListView), const Offset(0, -440));
      await tester.pumpAndSettle();
      expect(tester.getCenter(compartir), posicion);
      await tester.tap(find.byTooltip('Me gusta'));
      await tester.pumpAndSettle();
      expect(await repo.reaccion('boletin', 'ejemplo'), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
