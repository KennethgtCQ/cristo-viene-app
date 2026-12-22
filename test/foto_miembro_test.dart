import 'package:cv_app/data/services/foto_miembro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('Lee la foto privada con sesión y una sola solicitud', () async {
    var solicitudes = 0;
    final bytes = await descargarFotoMiembro(
      bucket: 'demo.test',
      ruta: 'miembros/uid/foto.png',
      sesion: () async => 'prueba',
      cliente: MockClient((req) async {
        solicitudes++;
        expect(
          req.url.toString(),
          'https://firebasestorage.googleapis.com/v0/b/demo.test/o/miembros%2Fuid%2Ffoto.png?alt=media',
        );
        expect(req.headers['Authorization'], 'Firebase prueba');
        return http.Response.bytes([137, 80, 78, 71], 200);
      }),
    );
    expect(bytes, [137, 80, 78, 71]);
    expect(solicitudes, 1);
  });

  test('Sin sesión no descarga y respeta la denegación de Storage', () async {
    var llamadas = 0;
    for (final token in [null, 'sin-permiso']) {
      await expectLater(
        descargarFotoMiembro(
          bucket: 'demo.test',
          ruta: 'miembros/uid/foto.png',
          sesion: () async => token,
          cliente: MockClient((_) async {
            llamadas++;
            return http.Response('', 403);
          }),
        ),
        throwsStateError,
      );
    }
    expect(llamadas, 1);
  });
}
