import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/constants/app_icons.dart';
import 'package:cv_app/core/widgets/app_card.dart';
import 'package:cv_app/core/widgets/app_icon.dart';
import 'package:cv_app/core/widgets/esqueleto.dart';
import 'package:cv_app/ui/perfil/widgets/avatar_perfil.dart';
import 'package:cv_app/core/widgets/app_imagen.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/inicio/views/inicio_screen.dart';
import 'package:cv_app/ui/boletin/widgets/tarjeta_publicacion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Noticias extends ContenidoRepositoryMock {
  String titulo = 'Publicación anterior';
  final recargas = <bool>[];

  @override
  Future<List<Evento>> eventosInicio() async => [
    Evento(
      id: 'ejemplo',
      titulo: 'Encuentro familiar',
      lugar: 'Templo',
      inicio: DateTime.now().add(const Duration(days: 1)),
      fin: DateTime.now().add(const Duration(days: 1, hours: 2)),
    ),
  ];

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
        GoRoute(
          path: '/perfil/editar',
          builder: (_, _) => const Scaffold(body: Text('Mi perfil')),
        ),
        GoRoute(path: '/boletin', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    await tester.binding.setSurfaceSize(const Size(393, 1100));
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
    expect(find.byType(EsqueletoTarjeta), findsNWidgets(3));
    await tester.pump();
    expect(find.byType(EsqueletoTarjeta), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    final portada = find.byType(AppImagen).first;
    final tarjeta = find.byType(AppCard).first;
    expect(
      tester.getBottomLeft(portada).dy - tester.getTopLeft(tarjeta).dy,
      55,
    );
    expect(
      tester.widget<Text>(find.text('Encuentro familiar')).style?.fontSize,
      16,
    );
    expect(
      tester.widget<Text>(find.text('Publicación anterior')).style?.fontSize,
      12,
    );
    final miniatura = find.descendant(
      of: find.byType(TarjetaPublicacion),
      matching: find.byType(AppImagen),
    );
    expect(tester.getSize(miniatura), const Size(130, 100));
    final biblia = find.byWidgetPredicate(
      (w) => w is AppIcon && w.asset == AppIcons.biblia,
    );
    expect(tester.getSize(biblia), const Size.square(40));
    await tester.binding.setSurfaceSize(const Size(320, 1100));
    await tester.pump();
    expect(tester.takeException(), isNull);
    router.push<void>('/boletin');
    await tester.pump(const Duration(milliseconds: 400));
    repo.titulo = 'Publicación más reciente';
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Publicación más reciente'), findsOneWidget);
    expect(repo.recargas, [false, true]);
    await tester.tap(find.byType(AvatarPerfil));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mi perfil'), findsOneWidget);
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InicioScreen), findsOneWidget);
  });
}
