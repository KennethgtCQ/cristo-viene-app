import 'dart:typed_data';

import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/admin_registro.dart';
import 'package:cv_app/data/repositories/admin_repository.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/admin/views/admin_panel_screen.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Datos extends Fake implements AdminRepository {
  String busqueda = '';
  static const miembro = AdminRegistro(
    id: 'uid',
    datos: {
      'nombre': 'Ana',
      'primerApellido': 'Gómez',
      'telefono': '88889999',
      'tituloEvento': 'Ingreso',
      'estadoCivil': 'Soltero',
      'direccion': {'provincia': 'San José', 'canton': 'Central'},
    },
  );

  @override
  Future<Pagina<AdminRegistro>> miembros({
    required String buscar,
    String? evento,
    DateTime? desde,
    DateTime? hasta,
  }) async {
    busqueda = buscar;
    return const Pagina([miembro]);
  }

  @override
  Future<Pagina<AdminRegistro>> formularios(String uid) async => const Pagina([
    AdminRegistro(id: 'uno', datos: {'tituloEvento': 'Primer retiro'}),
  ]);
  String categoria = '';
  String? correccion;

  @override
  Future<List<AdminRegistro>> publicacionesPublicadas() async => [];

  @override
  Future<void> resolverPublicacion({
    required String id,
    required bool aprobar,
    String motivo = '',
  }) async {
    if (!aprobar && id == 'p') correccion = motivo;
  }

  @override
  Future<List<AdminRegistro>> usuarios() async => [];

  @override
  Future<List<AdminRegistro>> ministerios() async => [
    AdminRegistro(id: 'm', datos: {'nombre': 'Coro', 'idCategoria': categoria}),
  ];

  @override
  Future<Map<String, String>> categoriasMinisterios() async => {'c1': 'Música'};

  @override
  Future<void> guardarMinisterio({
    String? id,
    required Map<String, dynamic> datos,
    Map<String, Uint8List> imagenes = const {},
  }) async {
    categoria = datos['idCategoria'] as String;
  }

  @override
  Future<int> totalUsuarios() async => 128;

  @override
  Future<List<AdminRegistro>> publicacionesRevision() async => [
    const AdminRegistro(
      id: 'p',
      datos: {
        'titulo': 'Encuentro',
        'categoria': 'Boletín',
        'autorNombre': 'Ana',
      },
    ),
  ];

  @override
  Future<List<AdminRegistro>> eventos() async => [
    const AdminRegistro(
      id: 'e',
      datos: {'titulo': 'Retiro', 'lugar': 'Templo'},
    ),
  ];

  @override
  Future<Pagina<AdminRegistro>> paginaUsuarios() async => const Pagina([
    AdminRegistro(
      id: 'u',
      datos: {
        'nombre': 'Raquel',
        'correoElectronico': 'r@example.test',
        'idRol': 'editor',
      },
    ),
  ]);
}

void main() {
  for (final ancho in [1280.0, 390.0]) {
    testWidgets('Resumen, navegación y usuarios a ancho $ancho', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(ancho, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final datos = _Datos();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AdminRepository>.value(value: datos),
            ChangeNotifierProvider(
              create: (_) => AuthViewModel(AuthRepositoryMock()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.claro(null),
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const AdminPanelScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('128'), findsOneWidget);
      expect(find.text('Encuentro'), findsOneWidget);
      expect(find.text('Retiro'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (ancho >= 800) {
        await tester.tap(find.text('Rechazar'));
        await tester.pumpAndSettle();
        final confirmar = find.widgetWithText(FilledButton, 'Rechazar').last;
        await tester.tap(confirmar);
        await tester.pumpAndSettle();
        expect(datos.correccion, isNull);
        await tester.enterText(
          find.byType(TextFormField),
          '  Agrega la hora  ',
        );
        await tester.tap(confirmar);
        await tester.pumpAndSettle();
        expect(datos.correccion, 'Agrega la hora');
      }
      if (ancho < 800) {
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        expect(find.text('Salir'), findsOneWidget);
      }
      await tester.tap(find.widgetWithText(ListTile, 'Usuarios'));
      await tester.pumpAndSettle();
      expect(find.text('Raquel'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (ancho >= 800) {
        await tester.tap(find.widgetWithText(ListTile, 'Ministerios'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sin categoría').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Música').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();
        expect(find.text('Música'), findsOneWidget);
        expect(find.text('Sin categoría'), findsNothing);
      }
      if (ancho < 800) {
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(ListTile, 'Miembros'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Gómez'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ana');
      expect(datos.busqueda, isEmpty);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(datos.busqueda, 'Ana');
      await tester.ensureVisible(find.text('Ver respuestas'));
      await tester.tap(find.text('Ver respuestas'));
      await tester.pumpAndSettle();
      expect(find.text('Soltero'), findsOneWidget);
      await tester.tap(find.text('Historial de formularios'));
      await tester.pumpAndSettle();
      expect(find.text('Primer retiro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
