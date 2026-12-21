import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/repositories/contenido_repository.dart';
import 'package:cv_app/data/repositories/contenido_repository_mock.dart';
import 'package:cv_app/l10n/app_localizations.dart';
import 'package:cv_app/ui/eventos/views/evento_detalle_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Eventos extends ContenidoRepositoryMock {
  String? estado;
  final ejemplo = Evento(
    id: 'test',
    titulo: 'Vigilia',
    lugar: 'Templo',
    texto: 'Entrada libre',
    inicio: DateTime(2030, 5, 12, 23),
    fin: DateTime(2030, 5, 12, 1, 30),
  );

  @override
  Future<Evento?> evento(String id) async => ejemplo;
  @override
  Future<String?> estadoAsistenciaEvento(String id) async => estado;
  @override
  Future<void> cambiarAsistenciaEvento(String id, String nuevo) async {
    estado = nuevo;
  }
}

void main() {
  for (final plataforma in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('Calendario tras confirmar asistencia en $plataforma', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = plataforma;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final repo = _Eventos();
      final llamadas = <MethodCall>[];
      const canal = MethodChannel('cv_app/calendario');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(canal, (call) async {
        llamadas.add(call);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(canal, null));
      await tester.binding.setSurfaceSize(const Size(320, 750));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        Provider<ContenidoRepository>.value(
          value: repo,
          child: MaterialApp(
            theme: AppTheme.claro(null),
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EventoDetalleScreen(idEvento: 'test'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final agregar = find.text('Agregar al calendario');
      expect(agregar, findsNothing);
      await tester.tap(find.text('Confirmar asistencia'));
      await tester.pumpAndSettle();
      expect(agregar, findsOneWidget);
      expect(llamadas, isEmpty);
      await tester.tap(agregar);
      await tester.pumpAndSettle();
      expect(llamadas.single.method, 'agregar');
      expect(llamadas.single.arguments, {
        'titulo': 'Vigilia',
        'descripcion': 'Entrada libre',
        'lugar': 'Templo',
        'inicio': repo.ejemplo.inicio.millisecondsSinceEpoch,
        'fin': DateTime(2030, 5, 13, 1, 30).millisecondsSinceEpoch,
      });
      await tester.tap(find.text('Cancelar asistencia'));
      await tester.pumpAndSettle();
      expect(agregar, findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
