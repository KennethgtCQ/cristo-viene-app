import 'dart:async';

import 'package:cv_app/core/theme/app_theme.dart';
import 'package:cv_app/data/models/contenido.dart';
import 'package:cv_app/data/services/audio_predicas.dart';
import 'package:cv_app/ui/predicas/widgets/mini_reproductor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

class _Audio extends Fake implements AudioPlayer {
  final estados = StreamController<PlayerState>.broadcast();
  bool cerrado = false;
  @override
  bool playing = true;
  @override
  ProcessingState get processingState => ProcessingState.ready;
  @override
  PlayerState get playerState => PlayerState(playing, processingState);
  @override
  Stream<PlayerState> get playerStateStream => estados.stream;
  @override
  Stream<PlayerException> get errorStream => const Stream.empty();
  @override
  Duration get position => const Duration(minutes: 5);
  @override
  Duration get duration => const Duration(minutes: 10);
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Future<void> pause() async {
    playing = false;
    estados.add(playerState);
  }

  @override
  Future<void> play() async {
    playing = true;
    estados.add(playerState);
  }

  @override
  Future<void> dispose() async {
    cerrado = true;
    await estados.close();
  }
}

void main() {
  testWidgets(
    'Mantiene la pista al salir, pausa, reanuda y cierra con animación',
    (tester) async {
      final audio = _Audio();
      final p = Predica(
        id: '1',
        titulo: 'Mensaje de prueba',
        autor: 'Autor',
        serie: 'Serie',
        minutos: 10,
        fecha: DateTime(2026),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.oscuro(null),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 500,
                child: ConMiniReproductor(child: SizedBox.expand()),
              ),
            ),
          ),
        ),
      );
      SesionPredica.activar(audio, p);
      expect(SesionPredica.mini.value, isNull);
      SesionPredica.salir(audio);
      await tester.pumpAndSettle();
      expect(find.text(p.titulo), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.5,
      );
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(audio.playing, isFalse);
      await tester.tap(find.byTooltip('Play'));
      await tester.pumpAndSettle();
      expect(audio.playing, isTrue);
      expect(SesionPredica.abrir(p), same(audio));
      await tester.pumpAndSettle();
      expect(find.text(p.titulo), findsNothing);
      SesionPredica.salir(audio);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close player'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(audio.cerrado, isTrue);
      expect(find.text(p.titulo), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(p.titulo), findsNothing);
    },
  );
}
