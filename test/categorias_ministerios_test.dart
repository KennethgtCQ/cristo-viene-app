import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/ministerios/views/ministerios_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Directorio extends Fake implements ContenidoRepository {
  int lecturas = 0;

  @override
  Future<Map<String, String>> categoriasMinisterios() async {
    lecturas++;
    return {'idA': 'Familias', 'idB': 'Música', 'idC': 'Sin uso'};
  }

  @override
  Future<List<Ministerio>> ministerios() async {
    lecturas++;
    return [
      for (var i = 0; i < 23; i++)
        Ministerio(
          id: '$i',
          nombre: 'Grupo $i',
          categoriaId: i < 20 ? 'idA' : ['idB', '', 'eliminada'][i - 20],
          descripcion: '',
          edades: '',
          reunion: '',
          lugar: '',
          imagenUrl: '',
        ),
    ];
  }
}

void main() {
  testWidgets(
    'Filtra por ID incluso después del registro 20 y conserva los antiguos',
    (tester) async {
      final repo = _Directorio();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ContenidoRepository>.value(value: repo),
            ChangeNotifierProvider(
              create: (_) => AuthViewModel(AuthRepositoryMock()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.claro(null),
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: MinisteriosScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Familias'), findsOneWidget);
      expect(find.text('Sin uso'), findsNothing);
      expect(find.text('Grupo 0'), findsOneWidget);
      await tester.tap(find.text('Música'));
      await tester.pumpAndSettle();
      expect(find.text('Grupo 20'), findsOneWidget);
      expect(find.text('Grupo 0'), findsNothing);
      await tester.tap(find.text('Sin categoría'));
      await tester.pumpAndSettle();
      expect(find.text('Grupo 20'), findsNothing);
      expect(find.text('Grupo 21'), findsOneWidget);
      expect(find.text('Grupo 22'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '22');
      await tester.pumpAndSettle();
      expect(find.text('Grupo 21'), findsNothing);
      expect(find.text('Grupo 22'), findsOneWidget);
      expect(repo.lecturas, 2);
    },
  );
}
