import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/contenido.dart';

class CalendarioService {
  static const _canal = MethodChannel('cv_app/calendario');

  static bool get disponible =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> abrir(Evento evento) async {
    final inicio = evento.inicio;
    var fin = evento.fin;
    if (fin.isBefore(inicio) &&
        fin.year == inicio.year &&
        fin.month == inicio.month &&
        fin.day == inicio.day) {
      // Firestore guarda una sola fecha para las dos horas.
      fin = DateTime(fin.year, fin.month, fin.day + 1, fin.hour, fin.minute);
    }
    await _canal.invokeMethod<void>('agregar', {
      'titulo': evento.titulo,
      'inicio': inicio.millisecondsSinceEpoch,
      'fin': fin.millisecondsSinceEpoch,
      'lugar': evento.lugar,
      'descripcion': evento.texto,
    });
  }
}
