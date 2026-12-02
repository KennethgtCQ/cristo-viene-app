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
typedef Verso = ({int numero, String etiqueta, String texto});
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
  for (final i in items) {
    if (i['type'] != 'verse' ||
        i['verse_numbers'].isEmpty ||
        i['lines'].isEmpty) {
      continue;
    }
    final n = i['verse_numbers'].first as int;
    final texto = (i['lines'] as List).join(' ');
    final anterior = versos[n];
    versos[n] = (
      numero: n,
      etiqueta: (i['verse_numbers'] as List).join('–'),
      texto: anterior == null ? texto : '${anterior.texto} $texto',
    );
  }
  return versos.values.toList();
}

class BibliaService {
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
          Uri.tryParse(meta['urlDescarga']?.toString() ?? '')?.host
                  .startsWith('cv-app-67cf4--biblia-') ==
              true) {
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

  Future<List<Libro>> abrir(String id) => _cargas.putIfAbsent(
    id,
    () => _abrir(id).whenComplete(() {
      _cargas.remove(id);
    }),
  );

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
    await prefs.setString('versionBibliaActiva', id);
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

  CollectionReference<Datos> get _raiz => FirebaseFirestore.instance
      .collection('usuarios')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('biblia');
  CollectionReference<Datos> marcas(String tipo) =>
      _raiz.doc(tipo).collection('items');
  DocumentReference<Datos> get plan => _raiz.doc('planLectura');
  Future<void> marcarDia(int dia) async {
    final ref = plan;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final actual =
          (await tx.get(ref)).data()?['diasCompletados'] as int? ?? 0;
      if (actual != dia) return;
      tx.set(ref, {
        'planId': 'biblia_por_capitulo',
        'diasCompletados': dia + 1,
        'diaActual': min(dia + 2, 1189),
        'activo': dia + 1 < 1189,
        'ultimaLectura': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> anotar(
    String tipo,
    String version,
    int libro,
    int cap,
    int verso,
    String valor,
  ) async {
    final id =
        '${tipo == "notas" ? "n" : "r"}_${version}_${libro}_${cap}_$verso';
    final ref = marcas(tipo).doc(id);
    if (valor.isEmpty) {
      await ref.delete();
      return;
    }
    final snap = await ref
        .get(const GetOptions(source: Source.cache))
        .catchError((_) => ref.get());
    await ref.set({
      'idVersion': version,
      'libro': libro,
      'capitulo': cap,
      'versiculo': verso,
      if (tipo == 'notas') 'texto': valor else 'color': valor,
      if (!snap.exists) 'fechaCreacion': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
