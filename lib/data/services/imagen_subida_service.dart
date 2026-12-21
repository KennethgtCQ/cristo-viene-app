import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

class ImagenSubidaService {
  static const _limiteOriginal = 12 * 1024 * 1024;
  static const _limiteComprimida = 500 * 1024;

  static Future<Uint8List?> elegir({
    bool logo = false,
    ImageSource source = ImageSource.gallery,
  }) async {
    final archivo = await ImagePicker().pickImage(source: source);
    if (archivo == null) return null;
    if (await archivo.length() > _limiteOriginal) {
      throw const FormatException('tamano-original');
    }

    final original = await archivo.readAsBytes();
    if (!_formatoPermitido(original)) {
      throw const FormatException('formato');
    }

    final tamanos = logo ? [480, 360, 240, 180] : [1280, 960, 720, 480];
    int? ladoOriginal;
    for (final tamano in tamanos) {
      final ladoAnterior = ladoOriginal;
      if (ladoAnterior != null && tamano >= ladoAnterior) continue;
      final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromUint8List(original),
        getTargetSize: (ancho, alto) {
          final lado = ancho > alto ? ancho : alto;
          ladoOriginal = lado;
          if (lado <= tamano) return const ui.TargetImageSize();
          return ancho >= alto
              ? ui.TargetImageSize(width: tamano)
              : ui.TargetImageSize(height: tamano);
        },
      );
      try {
        final fotograma = await codec.getNextFrame();
        try {
          final datos = await fotograma.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (datos != null && datos.lengthInBytes <= _limiteComprimida) {
            return datos.buffer.asUint8List(
              datos.offsetInBytes,
              datos.lengthInBytes,
            );
          }
        } finally {
          fotograma.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
    throw const FormatException('tamano-comprimido');
  }

  static bool _formatoPermitido(Uint8List bytes) {
    bool coincide(List<int> firma, [int inicio = 0]) {
      if (bytes.length < inicio + firma.length) return false;
      for (var i = 0; i < firma.length; i++) {
        if (bytes[inicio + i] != firma[i]) return false;
      }
      return true;
    }

    return coincide([0xff, 0xd8, 0xff]) ||
        coincide([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]) ||
        (coincide([0x52, 0x49, 0x46, 0x46]) &&
            coincide([0x57, 0x45, 0x42, 0x50], 8));
  }
}
