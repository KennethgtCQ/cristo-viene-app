import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<File> _archivo(String clave) async => File(
  '${(await getApplicationDocumentsDirectory()).path}/biblia_$clave.json',
);
Future<Uint8List?> leer(String clave) async {
  final file = await _archivo(clave);
  return await file.exists() ? file.readAsBytes() : null;
}

Future<void> guardar(String clave, Uint8List bytes) async {
  final file = await _archivo(clave);
  final temporal = File('${file.path}.tmp');
  await temporal.writeAsBytes(bytes, flush: true);
  await temporal.rename(file.path);
}
