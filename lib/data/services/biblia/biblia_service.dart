import 'copia_biblica.dart';

import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_io.dart' if (dart.library.js_interop) 'cache_web.dart' as cache;

typedef Datos = Map<String, dynamic>;

class Verso {
  const Verso({
    required this.numero,
    required this.etiqueta,
    required this.texto,
    this.titulo = '',
    this.parrafo = false,
    this.rojos = const [],
  });
  final int numero;
  final String etiqueta, texto, titulo;
  final bool parrafo;
  final List<TextRange> rojos;
}

typedef Libro = ({String nombre, List<List<Verso>> capitulos});

List<Libro> _procesar(Uint8List bytes) {
  final json = jsonDecode(utf8.decode(bytes));
  return [
    for (final b in json['books'])
      (
        nombre: b['human'] as String,
        capitulos: [for (final c in b['chapters']) _versos(c['items'])],
      ),
  ];
}

List<Verso> _versos(List items) {
  final versos = <int, Verso>{};
  var titulo = '';
  for (final i in items) {
    if (i['type'].toString().startsWith('heading')) {
      titulo = [if (titulo.isNotEmpty) titulo, ...i['lines']].join(' ');
      continue;
    }
    if (i['type'] != 'verse' ||
        i['verse_numbers'].isEmpty ||
        i['lines'].isEmpty) {
      continue;
    }
    final n = i['verse_numbers'].first as int;
    final texto = (i['lines'] as List).join(' ');
    final anterior = versos[n];
    var posicion = anterior == null ? 0 : anterior.texto.length + 1;
    final rojos = [...?anterior?.rojos];
    final lineas = i['rlw_lines'];
    if (lineas is List) {
      for (final linea in lineas.whereType<List>()) {
        for (final parte in linea.whereType<Map>()) {
          final tramo = parte['text'] as String;
          if (parte['rl'] == true) {
            rojos.add(TextRange(start: posicion, end: posicion + tramo.length));
          }
          posicion += tramo.length;
        }
        posicion++;
      }
    }
    versos[n] = Verso(
      titulo: anterior?.titulo ?? titulo,
      parrafo: anterior?.parrafo ?? (i['np'] == true),
      rojos: rojos,
      numero: n,
      etiqueta: (i['verse_numbers'] as List).join('–'),
      texto: anterior == null ? texto : '${anterior.texto} $texto',
    );
    titulo = '';
  }
  return versos.values.toList();
}

class BibliaService {
  BibliaService({
    String? Function()? usuarioActual,
    CopiaBiblica Function(String)? copia,
  }) : _usuarioActual = usuarioActual ?? _usuarioFirebase,
       _copia = copia ?? CopiaBiblicaFirestore.new;
  final CopiaBiblica Function(String) _copia;
  static String? _usuarioFirebase() => FirebaseAuth.instance.currentUser?.uid;
  final String? Function() _usuarioActual;
  static final instancia = BibliaService();
  String? _version;
  final versionActiva = ValueNotifier<String?>(null);
  List<Libro>? _libros;
  late SharedPreferences prefs;
  Datos catalogo = {};
  late final Future<void> _inicio = _iniciar();
  Future<void> iniciar() => _inicio;
  late Datos _incluidas;
  final _cargas = <String, Future<List<Libro>>>{};

  void _migrarEnlaces(Datos versiones) {
    for (final id in versiones.keys) {
      final meta = versiones[id];
      final incluida = _incluidas[id];
      if (incluida != null &&
          meta['checksum'] == incluida['checksum'] &&
          (Uri.tryParse(meta['urlDescarga']?.toString() ?? '')?.host
                      .startsWith('cv-app-67cf4--biblia-') ==
                  true ||
              Uri.tryParse(meta['urlDescarga']?.toString() ?? '')?.host ==
                  'cv-app-67cf4-biblia.web.app')) {
        meta['urlDescarga'] = incluida['urlDescarga'];
      }
    }
  }

  Future<void> _iniciar() async {
    prefs = await SharedPreferences.getInstance();
    _incluidas = jsonDecode(
      await rootBundle.loadString('assets/data/versiones_biblia.json'),
    );
    final guardado = prefs.getString('catalogoBiblia');
    catalogo = guardado == null ? _incluidas : jsonDecode(guardado);
    _migrarEnlaces(catalogo);
  }

  Future<void> actualizarCatalogo() async {
    final ahora = DateTime.now().millisecondsSinceEpoch;
    final ultima = prefs.getInt('ultimaConsultaCatalogoBiblia') ?? 0;
    if (ahora >= ultima &&
        ahora - ultima < const Duration(days: 1).inMilliseconds) {
      return;
    }
    final docs = await FirebaseFirestore.instance
        .collection('versionesBiblia')
        .get()
        .timeout(const Duration(seconds: 5));
    if (docs.docs.isNotEmpty) {
      catalogo = {
        for (final d in docs.docs)
          if (d.data()['activo'] == true)
            d.id: {
              for (final campo in [
                'nombre',
                'abreviatura',
                'idioma',
                'urlDescarga',
                'tamanioBytes',
                'checksum',
                'esPredeterminada',
                'activo',
                'orden',
              ])
                campo: d.data()[campo],
            },
      };
      _migrarEnlaces(catalogo);
      await prefs.setString('catalogoBiblia', jsonEncode(catalogo));
    }
    await prefs.setInt('ultimaConsultaCatalogoBiblia', ahora);
  }

  Future<List<Libro>> abrir(String id, {bool recordar = true}) async {
    final libros = await _cargas.putIfAbsent(
      id,
      () => _abrir(id).whenComplete(() {
        _cargas.remove(id);
      }),
    );
    if (recordar) await prefs.setString('versionBibliaActiva', id);
    return libros;
  }

  Future<List<Libro>> _abrir(String id) async {
    if (_version == id && _libros != null) return _libros!;
    final meta = catalogo[id];
    Uint8List bytes;
    if (id == 'NBLA') {
      bytes = (await rootBundle.load('assets/data/biblia_versos_NBLA.json'))
          .buffer
          .asUint8List();
    } else {
      final clave = meta['checksum'] as String;
      final local = await cache.leer(clave);
      if (local != null && sha256.convert(local).toString() == clave) {
        bytes = local;
      } else {
        final respuesta = await http
            .get(Uri.parse(meta['urlDescarga']))
            .timeout(const Duration(minutes: 3));
        bytes = respuesta.bodyBytes;
        if (respuesta.statusCode != 200 ||
            bytes.length != meta['tamanioBytes'] ||
            sha256.convert(bytes).toString() != clave) {
          throw StateError('Descarga incompleta');
        }
        await cache.guardar(clave, bytes);
      }
      final ids = {...?prefs.getStringList('versionesDescargadas'), id};
      await prefs.setStringList('versionesDescargadas', ids.toList());
    }
    final libros = await compute(_procesar, bytes);
    _version = id;
    _libros = libros;
    versionActiva.value = id;
    return libros;
  }

  ({int libro, int cap, Verso verso}) diario(List<Libro> libros) {
    final hoy = DateTime.now();
    final r = Random(hoy.year * 10000 + hoy.month * 100 + hoy.day);
    final b = r.nextInt(libros.length),
        c = r.nextInt(libros[b].capitulos.length);
    final versos = libros[b].capitulos[c];
    return (libro: b, cap: c, verso: versos[r.nextInt(versos.length)]);
  }

  final cambios = ValueNotifier<int>(0);
  String get _uid => _usuarioActual() ?? (throw StateError('Sesión requerida'));
  String _prefijo(String uid, String tipo) => 'biblia/$uid/$tipo/';
  String _id(String tipo, String version, int libro, int cap, int verso) =>
      '${tipo == "notas" ? "n" : "r"}_${version}_${libro}_${cap}_$verso';

  List<Datos> marcas(String tipo) {
    final usuario = _usuarioActual();
    if (usuario == null) return [];
    final prefijo = _prefijo(usuario, tipo);
    return [
      for (final key in prefs.getKeys().where((k) => k.startsWith(prefijo)))
        jsonDecode(prefs.getString(key)!) as Datos,
    ].where((v) => v['eliminada'] != true).toList();
  }

  String nota(String version, int libro, int cap, int verso) {
    final valor = prefs.getString(
      _prefijo(_uid, 'notas') + _id('notas', version, libro, cap, verso),
    );
    return valor == null ? '' : jsonDecode(valor)['texto'] as String? ?? '';
  }

  int get diasCompletados => prefs.getInt('biblia/$_uid/dias') ?? 0;
  Future<void> marcarDia(int dia) async {
    if (diasCompletados == dia && dia < 1189) {
      if (!await prefs.setInt('biblia/$_uid/dias', dia + 1)) {
        throw StateError('No se pudo guardar');
      }
    }
  }

  Future<void> anotar(
    String tipo,
    String version,
    int libro,
    int cap,
    int verso,
    String valor,
  ) async {
    final key = _prefijo(_uid, tipo) + _id(tipo, version, libro, cap, verso);
    final datos = {
      'idVersion': version,
      'libro': libro,
      'capitulo': cap,
      'versiculo': verso,
      if (valor.isNotEmpty) (tipo == 'notas' ? 'texto' : 'color'): valor,
      'eliminada': valor.isEmpty,
      'pendiente': true,
    };
    if (!await prefs.setString(key, jsonEncode(datos))) {
      throw StateError('No se pudo guardar');
    }
    cambios.value++;
  }

  Future<void>? _sincronizando;
  Future<void> sincronizar() =>
      _sincronizando ??= _sincronizar().whenComplete(() {
        _sincronizando = null;
      });

  Future<void> _sincronizar() async {
    await iniciar();
    final uid = _uid;
    final copia = _copia(uid);
    for (final tipo in ['notas', 'resaltados']) {
      final prefijo = _prefijo(uid, tipo);
      final claveRevision = 'revisionBiblia/$uid/$tipo';
      final revision = await copia.revision(tipo);
      final requiereRestaurar = prefs.getInt(claveRevision) != revision;
      final pendientes = <String, String>{};
      for (final key in prefs.getKeys().where((k) => k.startsWith(prefijo))) {
        final raw = prefs.getString(key)!;
        if (jsonDecode(raw)['pendiente'] == true) pendientes[key] = raw;
      }
      final cambios = pendientes.entries.toList();
      for (var i = 0; i < cambios.length; i += 100) {
        if (uid != _uid) throw StateError('La sesión cambió');
        final pagina = cambios.skip(i).take(100);
        final lote = <String, Datos?>{};
        for (final e in pagina) {
          final data = jsonDecode(e.value) as Datos;
          final eliminar = data.remove('eliminada') == true;
          data.remove('pendiente');
          lote[e.key.substring(prefijo.length)] = eliminar ? null : data;
        }
        await copia.guardar(tipo, lote);
        for (final e in pagina) {
          if (prefs.getString(e.key) != e.value) continue;
          final data = jsonDecode(e.value) as Datos;
          if (data['eliminada'] == true) {
            await prefs.remove(e.key);
          } else {
            data.remove('pendiente');
            await prefs.setString(e.key, jsonEncode(data));
          }
        }
      }
      // Recupera las copias previas y las notas de otros dispositivos al solicitar sincronización.
      final grupos = (cambios.length + 99) ~/ 100;
      if (!requiereRestaurar) {
        // Si otro dispositivo también escribió, su revisión se detectará en el siguiente toque.
        if (grupos == 0) continue;
        final finalRevision = await copia.revision(tipo);
        if (finalRevision == revision + grupos) {
          await prefs.setInt(claveRevision, revision + grupos);
          continue;
        }
      }
      final restauradas = <String>{};
      await for (final pagina in copia.paginas(tipo)) {
        if (uid != _uid) throw StateError('La sesión cambió');
        for (final doc in pagina.entries) {
          final key = prefijo + doc.key;
          restauradas.add(key);
          final local = prefs.getString(key);
          if (local != null && jsonDecode(local)['pendiente'] == true) continue;
          final valor = jsonEncode(doc.value);
          if (local != valor) await prefs.setString(key, valor);
        }
      }
      for (final key in prefs.getKeys().where(
        (k) => k.startsWith(prefijo) && !restauradas.contains(k),
      )) {
        final local = prefs.getString(key);
        if (local != null && jsonDecode(local)['pendiente'] != true) {
          await prefs.remove(key);
        }
      }
      await prefs.setInt(claveRevision, revision + grupos);
    }
    if (uid != _uid) throw StateError('La sesión cambió');
    final local = diasCompletados;
    final dias = await copia.sincronizarPlan(local);
    if (uid == _uid && dias > diasCompletados) {
      await prefs.setInt('biblia/$uid/dias', dias);
    }
    cambios.value++;
  }
}
