import 'package:cv_app/core/widgets/app_dropdown.dart';

import 'dart:convert';

import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/core/widgets/selector_direccion.dart';
import 'package:cv_app/data/models/catalogo_membresia.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/models/familia.dart';
import 'package:cv_app/data/models/usuario.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/data/repositories/familia_repository.dart';
import 'package:cv_app/data/repositories/familia_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:cv_app/ui/eventos/views/evento_detalle_screen.dart';
import 'package:cv_app/ui/eventos/views/membresia_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Sesion extends AuthRepositoryMock {
  @override
  Stream<Usuario?> get estadoUsuario => Stream.value(
    const Usuario(
      idUsuario: 'prueba',
      nombre: 'Ana',
      primerApellido: 'Ruiz',
      correoElectronico: 'ana@example.test',
      idRol: 'usuario',
      telefono: '+506 8888 1234',
    ),
  );
}

class _Eventos extends ContenidoRepositoryMock {
  Map<String, dynamic>? enviado;
  int confirmaciones = 0;
  @override
  Future<Evento?> evento(String id) async => Evento(
    id: id,
    titulo: 'Reunión',
    lugar: 'Templo',
    inicio: DateTime(2030),
    fin: DateTime(2030, 1, 1, 2),
    membresia: true,
  );
  @override
  Future<void> cambiarAsistenciaEvento(String idEvento, String estado) async {
    confirmaciones++;
  }

  @override
  Future<String> solicitarMembresia(
    String idEvento,
    Map<String, dynamic> datos,
  ) async {
    enviado = datos;
    return datos['telefono'] as String;
  }
}

Widget _app(Widget home, _Eventos repo) => MultiProvider(
  providers: [
    Provider<ContenidoRepository>.value(value: repo),
    Provider<FamiliaRepository>.value(value: FamiliaRepositoryMock()),
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(_Sesion()),
      lazy: false,
    ),
  ],
  child: MaterialApp(
    theme: AppTheme.claro(null),
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CatalogoMembresia cat;
  setUpAll(() async {
    cat = await CatalogoMembresia.local;
  });
  test('Catálogo y precarga de datos antiguos', () {
    expect(cat.zonas.length, 7);
    expect(cat.zonas.values.expand((cs) => cs.keys).length, 84);
    expect(
      cat.zonas.values.expand((cs) => cs.values).expand((ds) => ds).length,
      494,
    );
    final d = cat.resolver(
      const DireccionHogar(
        provincia: 'san jose',
        canton: 'CENTRAL',
        distrito: 'Carmen',
      ),
    );
    expect(d.provincia, 'San José');
    expect(d.distrito, 'Carmen');
  });
  testWidgets('Cada selección invalida los niveles dependientes', (
    tester,
  ) async {
    var d = const DireccionHogar();
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => SelectorDireccion(
              catalogo: cat,
              valor: d,
              onChanged: (v) => setState(() => d = v),
            ),
          ),
        ),
        _Eventos(),
      ),
    );
    AppDropdownFormField<String> campo(int i) =>
        tester.widget<AppDropdownFormField<String>>(
          find.byType(AppDropdownFormField<String>).at(i),
        );
    Future<void> cambiar(int i, String v) async {
      await tester.tap(find.byType(AppDropdownFormField<String>).at(i));
      await tester.pumpAndSettle();
      final opcion = find.widgetWithText(MenuItemButton, v);
      await tester.ensureVisible(opcion);
      await tester.tap(opcion);
      await tester.pumpAndSettle();
    }

    expect(campo(1).onChanged, isNull);
    expect(campo(2).onChanged, isNull);
    await cambiar(0, 'Cartago');
    await cambiar(1, 'Paraíso');
    await cambiar(2, 'Orosi');
    await cambiar(1, 'Central');
    expect(d.distrito, isEmpty);
    await cambiar(0, 'San José');
    expect(d.canton, isEmpty);
    expect(campo(2).onChanged, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Salir del formulario no confirma asistencia', (tester) async {
    final repo = _Eventos();
    await tester.pumpWidget(
      _app(const EventoDetalleScreen(idEvento: 'e'), repo),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar asistencia'));
    await tester.pumpAndSettle();
    expect(find.byType(MembresiaScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.confirmaciones, 0);
    expect(repo.enviado, isNull);
    expect(find.text('Confirmar asistencia'), findsOneWidget);
  });
  testWidgets(
    'Precarga, edita, omite preguntas condicionales y envía al final',
    (tester) async {
      final repo = _Eventos();
      await tester.binding.setSurfaceSize(const Size(340, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MembresiaScreen(
                    idEvento: 'e',
                    seleccionarFoto: ({required source}) async => base64Decode(
                      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
                    ),
                  ),
                ),
              ),
              child: const Text('Iniciar'),
            ),
          ),
          repo,
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tocar(String s) async {
        final f = find.text(s);
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pump(const Duration(milliseconds: 270));
        await tester.pumpAndSettle();
      }

      await tocar('Iniciar');
      expect(find.text('Queremos conocerte un poco más'), findsOneWidget);
      expect(find.text('Soltero'), findsNothing);
      await tocar('Comenzar');
      await tocar('Anterior');
      await tocar('Comenzar');
      await tocar('Soltero');
      expect(find.text('8888 1234'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '88889999');
      await tocar('Siguiente');
      expect(
        tester
            .widget<SelectorDireccion>(find.byType(SelectorDireccion))
            .valor
            .canton,
        'Paraíso',
      );
      await tocar('Siguiente');
      await tester.enterText(find.byType(TextField), '0321');
      await tocar('Siguiente');
      await tocar('Sí');
      await tocar('Sí');
      await tester.enterText(find.byType(TextField), 'adrian');
      await tester.pumpAndSettle();
      await tocar(cat.grupos.first);
      await tocar('Anterior');
      for (var i = 0; i < 3; i++) {
        await tocar('No');
      }
      await tocar('Galería');
      await tocar('Siguiente');
      expect(repo.enviado, isNull);
      await tocar('Teléfono');
      expect(find.text('8888 9999'), findsOneWidget);
      for (var i = 0; i < 8; i++) {
        await tocar('Siguiente');
      }
      await tocar('Enviar solicitud');
      expect(repo.enviado?['telefono'], '88889999');
      expect(repo.enviado?['asiste'], '03/21');
      expect(repo.enviado?['grupos'], isEmpty);
      expect(find.text('¡Gracias por tu solicitud!'), findsOneWidget);
      await tocar('Aceptar');
      expect(find.text('Iniciar'), findsOneWidget);
    },
  );
}
