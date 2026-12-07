import 'package:cv_app/data/services/biblia/copia_biblica.dart';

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

class _CopiaDePrueba implements CopiaBiblica {
  final tablas = <String, Map<String, RegistroBiblico>>{};
  final revisiones = <String, int>{};
  int dias = 0, cargas = 0, escrituras = 0;
  bool interrumpir = true;
  @override
  Future<int> revision(String tipo) async => revisiones[tipo] ?? 0;
  @override
  Future<void> guardar(String tipo, Map<String, RegistroBiblico?> lote) async {
    if (interrumpir && escrituras == 1) throw StateError('sin red');
    expect(lote.length, lessThanOrEqualTo(100));
    final tabla = tablas.putIfAbsent(tipo, () => {});
    for (final e in lote.entries) {
      if (e.value == null) {
        tabla.remove(e.key);
      } else {
        tabla[e.key] = e.value!;
      }
    }
    escrituras++;
    revisiones[tipo] = (revisiones[tipo] ?? 0) + 1;
  }

  @override
  Stream<Map<String, RegistroBiblico>> paginas(String tipo) async* {
    cargas++;
    yield tablas[tipo] ?? {};
  }

  @override
  Future<int> sincronizarPlan(int local) async =>
      dias = local > dias ? local : dias;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Sincronización explícita por lotes, reintento, borrado y restauración',
    () async {
      SharedPreferences.setMockInitialValues({});
      final copia = _CopiaDePrueba()..dias = 4;
      BibliaService telefono() =>
          BibliaService(usuarioActual: () => 'ana', copia: (_) => copia);
      final movil = telefono();
      await movil.iniciar();
      for (var verso = 1; verso <= 101; verso++) {
        await movil.anotar('notas', 'NBLA', 1, 1, verso, 'nota $verso');
      }
      expect(copia.tablas, isEmpty);
      await expectLater(movil.sincronizar(), throwsStateError);
      expect(copia.tablas['notas'], hasLength(100));
      copia.interrumpir = false;
      await movil.sincronizar();
      expect(copia.tablas['notas'], hasLength(101));
      expect(movil.diasCompletados, 4);
      final cargas = copia.cargas;
      await movil.sincronizar();
      expect(copia.escrituras, 2);
      expect(copia.cargas, cargas);
      await movil.anotar('notas', 'NBLA', 1, 1, 1, '');
      expect(copia.tablas['notas'], hasLength(101));
      await movil.sincronizar();
      expect(copia.tablas['notas'], hasLength(100));
      SharedPreferences.setMockInitialValues({});
      final nuevo = telefono();
      await nuevo.iniciar();
      expect(nuevo.marcas('notas'), isEmpty);
      await nuevo.sincronizar();
      expect(nuevo.marcas('notas'), hasLength(100));
      expect(nuevo.diasCompletados, 4);
    },
  );
  test('Notas, resaltados y progreso sobreviven al reinicio sin Firebase y se aíslan por cuenta', () async {
    SharedPreferences.setMockInitialValues({});
    var uid = 'ana';
    final autor = BibliaService(usuarioActual: () => uid);
    await autor.iniciar();
    await autor.anotar('notas', 'NBLA', 1, 1, 1, 'mi nota');
    await autor.anotar('resaltados', 'NBLA', 1, 1, 2, 'oro');
    await autor.marcarDia(0);
    final reinicio = BibliaService(usuarioActual: () => uid);
    await reinicio.iniciar();
    expect(reinicio.nota('NBLA', 1, 1, 1), 'mi nota');
    expect(reinicio.marcas('resaltados'), hasLength(1));
    expect(reinicio.diasCompletados, 1);
    uid = 'bea';
    expect(reinicio.marcas('notas'), isEmpty);
    expect(reinicio.diasCompletados, 0);
    uid = 'ana';
    await reinicio.anotar('notas', 'NBLA', 1, 1, 1, '');
    expect(reinicio.marcas('notas'), isEmpty);
  });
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
