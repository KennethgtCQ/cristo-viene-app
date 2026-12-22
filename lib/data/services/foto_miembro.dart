import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Las fotos guardadas por Admin SDK no tienen un enlace de descarga.
/// La petición con sesión sigue sujeta a las reglas de Firebase Storage.
Future<Uint8List> descargarFotoMiembro({
  required String bucket,
  required String ruta,
  required Future<String?> Function() sesion,
  required http.Client cliente,
}) async {
  if (!RegExp(r'^miembros/[^/]+/[^/]+\.png$').hasMatch(ruta)) {
    throw const FormatException('Ruta de membresía inválida');
  }
  final token = await sesion();
  if (token == null || token.isEmpty) throw StateError('Sesión requerida');
  final uri = Uri(
    scheme: 'https',
    host: 'firebasestorage.googleapis.com',
    pathSegments: ['v0', 'b', bucket, 'o', ruta],
    queryParameters: {'alt': 'media'},
  );
  final solicitud = http.Request('GET', uri)
    ..followRedirects = false
    ..headers['Authorization'] = 'Firebase $token';
  final respuesta = await cliente.send(solicitud);
  if (respuesta.statusCode != 200) {
    throw StateError('Foto no disponible (${respuesta.statusCode})');
  }
  final bytes = BytesBuilder(copy: false);
  await for (final bloque in respuesta.stream) {
    if (bytes.length + bloque.length > 512000) {
      throw const FormatException('Foto demasiado grande');
    }
    bytes.add(bloque);
  }
  return bytes.takeBytes();
}
