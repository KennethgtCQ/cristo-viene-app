import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cv_app/data/services/biblia/biblia_service.dart';

class _DirectorioLocal extends PathProviderPlatform {
  _DirectorioLocal(this.ruta);
  final String ruta;

  @override
  Future<String?> getApplicationDocumentsPath() async => ruta;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'abre las cuatro Biblias desde el dispositivo y recuerda la versión',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directorio = await Directory.systemTemp.createTemp('cv-biblia-');
      final anterior = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _DirectorioLocal(directorio.path);
      addTearDown(() async {
        PathProviderPlatform.instance = anterior;
        await directorio.delete(recursive: true);
      });
      for (final id in ['NBLA', 'NVI', 'NBV', 'NTV']) {
        final lector = BibliaService();
        await lector.iniciar();
        if (id != 'NBLA') {
          final checksum = lector.catalogo[id]['checksum'];
          final origen = File('hosting/biblia/versos_$id.json');
          await File('${directorio.path}/biblia_$checksum.json').writeAsString(
            (await origen.readAsString()).replaceAll('\r\n', '\n'),
          );
        }
        final libros = await lector.abrir(id);
        expect(libros.length, 66);
        expect(libros.first.capitulos.first.first.texto, isNotEmpty);
        expect(libros.last.capitulos.last.last.texto, isNotEmpty);
        expect(lector.prefs.getString('versionBibliaActiva'), id);
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
