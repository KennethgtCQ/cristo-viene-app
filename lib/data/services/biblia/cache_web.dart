import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<Uint8List?> leer(String clave) async {
  final cache = await web.window.caches.open('cv-biblia').toDart;
  final res = await cache.match('/biblia-local/$clave'.toJS).toDart;
  if (res == null) return null;
  return (await res.arrayBuffer().toDart).toDart.asUint8List();
}

Future<void> guardar(String clave, Uint8List bytes) async {
  final cache = await web.window.caches.open('cv-biblia').toDart;
  await cache.put('/biblia-local/$clave'.toJS, web.Response(bytes.toJS)).toDart;
}
