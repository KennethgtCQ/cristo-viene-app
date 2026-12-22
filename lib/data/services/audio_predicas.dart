import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/contenido.dart';

/// La sesión conserva la pista al desmontar la pantalla de detalle.
class SesionPredica {
  SesionPredica._(this.audio, this.predica);
  final AudioPlayer audio;
  final Predica predica;
  static SesionPredica? actual;
  static final mini = ValueNotifier<SesionPredica?>(null);
  StreamSubscription<PlayerState>? _estado;
  StreamSubscription<PlayerException>? _errores;
  bool _enDetalle = true;

  static AudioPlayer abrir(Predica predica) {
    final sesion = actual;
    if (sesion == null || sesion.predica.id != predica.id) return AudioPlayer();
    sesion._enDetalle = true;
    scheduleMicrotask(() {
      if (mini.value == sesion && sesion._enDetalle) mini.value = null;
    });
    return sesion.audio;
  }

  static void activar(AudioPlayer audio, Predica predica) {
    final previa = actual;
    if (previa?.audio != audio) {
      previa?.cerrar();
      final sesion = SesionPredica._(audio, predica);
      actual = sesion;
      sesion._estado = audio.playerStateStream.listen((estado) {
        if (!sesion._enDetalle && sesion.terminada) sesion.cerrar();
      });
      sesion._errores = audio.errorStream.listen((_) {
        if (!sesion._enDetalle) sesion.cerrar();
      });
    }
    AudioPredicas.instancia?.conectar(audio, predica);
  }

  bool get terminada =>
      audio.processingState == ProcessingState.completed ||
      audio.processingState == ProcessingState.idle;

  static void salir(AudioPlayer audio) {
    final sesion = actual;
    if (sesion == null || sesion.audio != audio) {
      unawaited(audio.dispose());
      return;
    }
    sesion._enDetalle = false;
    scheduleMicrotask(() {
      if (actual != sesion || sesion._enDetalle) return;
      if (sesion.terminada) {
        sesion.cerrar();
      } else {
        mini.value = sesion;
      }
    });
  }

  void cerrar() {
    if (actual != this) return;
    actual = null;
    mini.value = null;
    _estado?.cancel();
    _errores?.cancel();
    AudioPredicas.instancia?.desconectar(audio);
    unawaited(audio.dispose());
  }
}

class AudioPredicas extends BaseAudioHandler with SeekHandler {
  static AudioPredicas? instancia;

  static Future<void> iniciar() async {
    final movil =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (kIsWeb || !movil || instancia != null) return;
    instancia = await AudioService.init(
      builder: AudioPredicas.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.cristoviene.app.predicas',
        androidNotificationChannelName: 'Prédicas',
        androidStopForegroundOnPause: false,
        rewindInterval: Duration(seconds: 10),
        fastForwardInterval: Duration(seconds: 10),
      ),
    );
  }

  AudioPlayer? _audio;
  StreamSubscription<PlaybackEvent>? _eventos;
  StreamSubscription<double>? _velocidad;

  Future<void> configurarSesion() async {
    final sesion = await AudioSession.instance;
    await sesion.configure(const AudioSessionConfiguration.music());
  }

  void conectar(AudioPlayer audio, Predica predica) {
    final anterior = _audio;
    if (anterior != null) {
      desconectar(anterior);
      if (anterior != audio) unawaited(anterior.stop());
    }
    _audio = audio;
    mediaItem.add(
      MediaItem(
        id: predica.id,
        title: predica.titulo,
        album: predica.serie,
        artist: predica.autor,
        duration: audio.duration,
        artUri: predica.imagenUrl.startsWith('https://')
            ? Uri.tryParse(predica.imagenUrl)
            : null,
      ),
    );
    _eventos = audio.playbackEventStream.listen((_) => _actualizar(audio));
    _velocidad = audio.speedStream.listen((_) => _actualizar(audio));
  }

  void desconectar(AudioPlayer audio) {
    if (_audio != audio) return;
    _audio = null;
    _eventos?.cancel();
    _velocidad?.cancel();
    playbackState.add(PlaybackState());
    mediaItem.add(null);
  }

  void _actualizar(AudioPlayer audio) {
    if (_audio != audio) return;
    if (audio.processingState == ProcessingState.idle) {
      desconectar(audio);
      return;
    }
    final item = mediaItem.value;
    if (item != null &&
        audio.duration != null &&
        item.duration != audio.duration) {
      mediaItem.add(item.copyWith(duration: audio.duration));
    }
    final completo = audio.processingState == ProcessingState.completed;
    final activo = audio.playing && !completo;
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.rewind,
          activo ? MediaControl.pause : MediaControl.play,
          MediaControl.fastForward,
        ],
        androidCompactActionIndices: const [0, 1, 2],
        systemActions: const {MediaAction.seek},
        processingState: switch (audio.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: activo,
        updatePosition: audio.position,
        bufferedPosition: audio.bufferedPosition,
        speed: audio.speed,
      ),
    );
    if (completo && audio.playing) unawaited(audio.pause());
  }

  @override
  Future<void> play() async {
    final audio = _audio;
    if (audio == null) return;
    if (audio.processingState == ProcessingState.completed) {
      await audio.seek(Duration.zero);
    }
    if (_audio == audio) await audio.play();
  }

  @override
  Future<void> pause() async {
    await _audio?.pause();
  }

  @override
  Future<void> seek(Duration position) async {
    final audio = _audio;
    if (audio == null) return;
    final duracion = audio.duration;
    if (duracion == null) return;
    await audio.seek(
      Duration(
        milliseconds: position.inMilliseconds.clamp(0, duracion.inMilliseconds),
      ),
    );
  }

  @override
  Future<void> stop() async {
    final audio = _audio;
    if (audio == null) return;
    desconectar(audio);
    await audio.stop();
  }

  @override
  Future<void> onTaskRemoved() => stop();
}
