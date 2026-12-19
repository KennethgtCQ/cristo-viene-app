import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/inicio/views/inicio_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Noticias extends ContenidoRepositoryMock {
  String titulo = 'Publicación anterior';
  final recargas = <bool>[];

  @override
  Future<List<Evento>> eventosInicio() async => [];

  @override
  Future<List<Publicacion>> noticiasInicio({bool actualizar = false}) async {
    recargas.add(actualizar);
    return [
      Publicacion(
        id: 'prueba',
        categoria: 'general',
        titulo: titulo,
        resumen: '',
        cuerpo: '',
        fecha: DateTime(2026),
        autor: 'Boletín',
        imagenUrl: '',
        destacada: false,
      ),
    ];
  }
}

void main() {
  testWidgets('Novedades se actualiza al regresar del Boletín', (tester) async {
    final repo = _Noticias();
    final router = GoRouter(
      initialLocation: '/inicio',
      routes: [
        GoRoute(
          path: '/inicio',
          builder: (_, _) => const Scaffold(body: InicioScreen()),
        ),
        GoRoute(path: '/boletin', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    await tester.binding.setSurfaceSize(const Size(450, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ContenidoRepository>.value(value: repo),
          ChangeNotifierProvider(
            create: (_) => AuthViewModel(AuthRepositoryMock()),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.claro(null),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Publicación anterior'), findsOneWidget);
    router.push<void>('/boletin');
    await tester.pump(const Duration(milliseconds: 400));
    repo.titulo = 'Publicación más reciente';
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Publicación más reciente'), findsOneWidget);
    expect(repo.recargas, [false, true]);
  });
}
