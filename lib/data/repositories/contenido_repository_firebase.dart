import 'package:flutter/material.dart' show DateUtils;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/contenido.dart';
import '../repositories/contenido_repository.dart';
import '../services/auth_service.dart';
import '../services/contenido_service.dart';

/// Fuente Firestore para eventos, ministerios, boletín, prédicas y oraciones.
class ContenidoRepositoryFirebase implements ContenidoRepository {
  ContenidoRepositoryFirebase({required this._contenido, required this._auth});

  final ContenidoService _contenido;
  final AuthService _auth;

  Future<Pagina<T>> _pagina<T>(Query<Map<String,dynamic>> consulta,
      T Function(DocumentSnapshot<Map<String,dynamic>>) convertir) async {
    final docs = (await consulta.limit(20).get()).docs;
    return Pagina(docs.map(convertir).toList(), docs.length < 20 ? null :
      () => _pagina(consulta.startAfterDocument(docs.last), convertir));
  }
  @override
  Future<Pagina<Publicacion>> paginaBoletin() => _pagina(FirebaseFirestore.instance.collection('boletin')
    .where('estado', isEqualTo: 'publicada').orderBy('fechaPublicacion', descending: true), _publicacion);
  @override
  Future<Pagina<Peticion>> paginaOraciones() => _pagina(FirebaseFirestore.instance.collection('peticionesOracion')
    .where('visibilidad', isEqualTo: 'publica')
    .where(Filter.or(Filter('esAnonima', isEqualTo: false), Filter('idAutor', isNull: true)))
    .orderBy('fechaActualizacion', descending: true), _peticion);
  @override
  Future<List<Publicacion>> noticiasInicio() async =>
    (await _contenido.publicaciones(limite: 2)).map(_publicacion).toList();
  @override
  Future<List<Evento>> eventosInicio() async {
    final hoy = DateTime.now();
    final consulta = FirebaseFirestore.instance.collection('eventos').where('activo', isEqualTo: true)
      .where('fecha', isGreaterThanOrEqualTo: DateTime(hoy.year,hoy.month,hoy.day)).orderBy('fecha');
    Query<Map<String,dynamic>> pagina = consulta;
    final candidatos = <Evento>[];
    while (true) {
      final docs = (await pagina.limit(12).get()).docs;
      for (final doc in docs) {
        final e = _evento(doc);
        if (candidatos.isNotEmpty && DateUtils.dateOnly(e.inicio).isAfter(DateUtils.dateOnly(candidatos.first.inicio))) {
          candidatos.sort((a,b) => a.inicio.compareTo(b.inicio));
          return candidatos.take(1).toList();
        }
        if(e.esProximo) candidatos.add(e);
      }
      if (docs.length < 12) break;
      pagina = consulta.startAfterDocument(docs.last);
    }
    candidatos.sort((a,b) => a.inicio.compareTo(b.inicio));
    return candidatos.take(1).toList();
  }

  @override
  Future<List<Evento>> eventos() async =>
      (await _contenido.eventos()).map(_evento).toList()
        ..sort((a, b) => a.inicio.compareTo(b.inicio));

  @override
  Future<Evento?> evento(String id) async {
    final snapshot = await _contenido.evento(id);
    if (!snapshot.exists || snapshot.data()?['activo'] != true) return null;
    return _evento(snapshot);
  }

  @override
  Future<String?> estadoAsistenciaEvento(String idEvento) async {
    final uid = _auth.uidActual;
    if (uid == null) return null;
    return _contenido.estadoAsistenciaEvento(idEvento, uid);
  }

  @override
  Future<void> cambiarAsistenciaEvento(String idEvento, String estado) async {
    final uid = _auth.uidActual;
    if (uid == null) throw StateError('Inicia sesión para inscribirte.');
    await _contenido.cambiarAsistenciaEvento(
      idEvento: idEvento,
      uid: uid,
      estado: estado,
    );
  }

  @override
  Future<List<Predica>> predicas() async {
    final prefs = await SharedPreferences.getInstance();
    final clave = 'catalogoPredicas.${_auth.uidActual}';
    final guardado = prefs.getString(clave);
    final anterior = guardado == null ? null : jsonDecode(guardado) as Map;
    List predicas;
    if (anterior != null && (anterior['vence'] as int) > DateTime.now().millisecondsSinceEpoch) {
      predicas = anterior['predicas'] as List;
    } else {
      try {
        final respuesta = await FirebaseFunctions.instance.httpsCallable(
          'catalogoPredicasSoundCloud',
          options: HttpsCallableOptions(timeout: const Duration(seconds: 125)),
        ).call<Map<String,dynamic>>();
        predicas = respuesta.data['predicas'] as List;
        if (respuesta.data['vence'] is int) await prefs.setString(clave, jsonEncode(respuesta.data));
      } on FirebaseFunctionsException catch (e) {
        if (anterior == null || !['unavailable','deadline-exceeded'].contains(e.code)) rethrow;
        predicas = anterior['predicas'] as List;
      }
    }
    return predicas.map((item) {
      final datos = item as Map;
      return Predica(
        id: _texto(datos['id']),
        serie: _texto(datos['serie']),
        titulo: _texto(datos['titulo']),
        minutos: _numero(datos['minutos']).toInt(),
        fecha: DateTime.tryParse(_texto(datos['fecha'])) ?? DateTime(1970),
        imagenUrl: _texto(datos['imagenUrl']),
        autor: _texto(datos['autor']),
        permalink: _texto(datos['permalink']),
      );
    }).toList();
  }

  @override
  Future<List<Ministerio>> ministerios() async {
    final docs = await _contenido.ministerios();
    final eventos = await this.eventos();
    return docs.map((doc) => _ministerio(doc, eventos)).toList();
  }

  @override
  Future<Ministerio?> ministerio(String id) async {
    final doc = await _contenido.ministerio(id);
    final datos = doc.data();
    if (!doc.exists ||
        datos == null ||
        datos['activo'] != true ||
        datos['publico'] != true) {
      return null;
    }
    final eventos = (await _contenido.eventos(ministerio: id)).map(_evento).toList()..sort((a,b) => a.inicio.compareTo(b.inicio));
    return _ministerio(doc, eventos);
  }

  @override
  Future<List<Publicacion>> publicaciones() async =>
      (await _contenido.publicaciones()).map(_publicacion).toList();

  @override
  Future<Publicacion?> publicacion(String id) async {
    final doc = await _contenido.publicacion(id);
    final datos = doc.data();
    if (!doc.exists || datos == null || datos['estado'] != 'publicada') {
      return null;
    }
    return _publicacion(doc);
  }

  @override
  Future<List<Peticion>> peticiones() async =>
      (await _contenido.peticiones()).map(_peticion).toList();

  @override
  Future<List<Peticion>> misPeticiones() async {
    final uid = _auth.uidActual;
    if (uid == null) return const [];
    return (await _contenido.misPeticiones(uid)).map(_peticion).toList();
  }

  @override
  Future<void> crearPeticion({
    required String texto,
    required bool anonima,
  }) async {
    final uid = _auth.uidActual;
    if (uid == null) {
      throw StateError('Inicia sesión para enviar una petición.');
    }
    final perfil =
        await _contenido.obtenerPerfil(uid) ?? const <String, dynamic>{};
    await _contenido.crearPeticion({
      'idAutor': uid,
      'autorNombre': anonima
          ? ''
          : '${_texto(perfil['nombre'])} ${_texto(perfil['primerApellido'])}'
                .trim(),
      'autorFotoUrl': anonima ? '' : _texto(perfil['fotoUrl']),
      'titulo': texto.trim().split('\n').first,
      'texto': texto.trim(),
      'idTipo': 'oracion',
      'esAnonima': anonima,
      'visibilidad': 'publica',
      'contadorComentarios': 0,
      'contadorOraciones': 0,
      'fechaCreacion': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  String get _uid => _auth.uidActual ?? (throw StateError('Inicia sesión.'));
  DocumentReference<Map<String, dynamic>> get _preferencias => FirebaseFirestore
      .instance
      .collection('usuarios')
      .doc(_uid)
      .collection('preferencias')
      .doc('config');

  @override
  Future<void> leerAviso(String id) async {
    await FirebaseFunctions.instance.httpsCallable('leerNotificacion').call({
      'id': id,
    });
  }

  @override
  Future<Map<String, bool>> preferenciasAvisos() async {
    final valor = (await _preferencias.get()).data()?['notificaciones'];
    return valor is Map ? Map<String, bool>.from(valor) : {};
  }

  @override
  Future<void> guardarPreferenciaAviso(String clave, bool valor) =>
      _preferencias.set({
        'notificaciones': {clave: valor},
      }, SetOptions(merge: true));

  CollectionReference<Map<String, dynamic>> _hijos(
    String coleccion,
    String id,
    String tipo,
  ) =>
      FirebaseFirestore.instance.collection(coleccion).doc(id).collection(tipo);
  DocumentReference<Map<String, dynamic>> _reaccion(
    String coleccion,
    String id,
  ) => _hijos(
    coleccion,
    id,
    coleccion == 'boletin' ? 'likes' : 'oraciones',
  ).doc(_uid);
  @override
  Future<bool> reaccion(String coleccion, String id) async =>
      (await _reaccion(coleccion, id).get()).exists;
  @override
  Future<void> reaccionar(String coleccion, String id, bool activar) async {
    final ref = _reaccion(coleccion, id);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      if ((await tx.get(ref)).exists == activar) return;
      if (activar) {
        tx.set(ref, {if (coleccion != 'boletin') 'fechaCreacion': FieldValue.serverTimestamp()});
      } else {
        tx.delete(ref);
      }
    });
  }

  @override
  Future<List<String>> comentarios(String coleccion, String id) async =>
      (await _hijos(
            coleccion,
            id,
            'comentarios',
          ).orderBy('fechaCreacion', descending: true).limit(30).get()).docs
          .map((d) => _texto(d.data()['texto']))
          .toList();
  @override
  Future<void> comentar(String coleccion, String id, String texto) async {
    final uid = _uid;
    final perfil = await _contenido.obtenerPerfil(uid);
    await _hijos(coleccion, id, 'comentarios').add({
      'idAutor': uid,
      'autorNombre': [_texto(perfil?['nombre']), _texto(perfil?['primerApellido'])].join(' ').trim(),
      'autorFotoUrl': _texto(perfil?['fotoUrl']),
      'texto': texto.trim(),
      'fechaCreacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<Notificacion>> notificaciones() async {
    final uid = _auth.uidActual;
    if (uid == null) return const [];
    return (await _contenido.notificaciones(uid)).map(_notificacion).toList();
  }

  Evento _evento(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final fecha = _fecha(data['fecha']);
    return Evento(
      id: doc.id,
      idMinisterio: data['idMinisterio'] as String?,
      titulo: _texto(data['titulo']),
      inicio: _conHora(fecha, data['horaInicio']),
      fin: _conHora(fecha, data['horaFin']),
      lugar: _texto(data['lugar']),
      imagenUrl: _texto(data['imagenPortada']),
      contadorAsistentes: _numero(data['contadorAsistentes']),
      texto: _texto(data['texto']),
    );
  }

  Ministerio _ministerio(
    DocumentSnapshot<Map<String, dynamic>> doc,
    List<Evento> eventos,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final edades = data['rangoEdad'];
    return Ministerio(
      id: doc.id,
      nombre: _texto(data['nombre']),
      categoriaId: _texto(data['idCategoria']),
      descripcion: _texto(data['descripcion']),
      edades: edades is Map
          ? '${_texto(edades['edadMinima'])} - ${_texto(edades['edadMaxima'])}'
          : '',
      reunion: _texto(data['horario']),
      lugar: _texto(data['lugar']),
      imagenUrl: _texto(data['imagenFondo'] ?? data['logo']),
      eventos: eventos
          .where((evento) => evento.idMinisterio == doc.id)
          .toList(),
    );
  }

  Publicacion _publicacion(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Publicacion(
      id: doc.id,
      categoria: _texto(data['idCategoria']),
      titulo: _texto(data['titulo']),
      resumen: _resumen(_texto(data['texto'])),
      cuerpo: _texto(data['texto']),
      fecha: _fecha(data['fechaPublicacion'] ?? data['fechaCreacion']),
      autor: _texto(data['autorNombre']),
      imagenUrl: _texto(data['imagenPortada']),
      destacada: data['destacada'] == true,
      meGustas: _numero(data['contadorLikes']),
      comentarios: _numero(data['contadorComentarios']),
    );
  }

  Peticion _peticion(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final anonima = data['esAnonima'] == true;
    return Peticion(
      id: doc.id,
      autor: anonima ? '' : _texto(data['autorNombre']),
      anonima: anonima,
      texto: _texto(data['texto']),
      fecha: _fecha(data['fechaCreacion']),
      oraciones: _numero(data['contadorOraciones']),
      comentarios: _numero(data['contadorComentarios']),
      titulo: _texto(data['titulo']),
    );
  }

  Notificacion _notificacion(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final tipo = switch (_texto(data['tipo'])) {
      'evento' => TipoNotificacion.evento,
      'anuncio' ||
      'boletin' ||
      'boletinAprobado' ||
      'boletinRechazado' => TipoNotificacion.anuncio,
      'recordatorio' => TipoNotificacion.recordatorio,
      'ministerio' || 'ministerios' => TipoNotificacion.ministerio,
      _ => TipoNotificacion.peticion,
    };
    final meta = data['meta'];
    return Notificacion(
      id: doc.id,
      tipo: tipo,
      leida: data['leida'] == true,
      titulo: _texto(data['titulo']),
      subtitulo: _texto(data['subtitulo'] ?? data['grupo']),
      detalle: _texto(
        data['detalle'] ?? (meta is Map ? meta['detalle'] : null),
      ),
      fecha: _fecha(data['fechaActualizacion'] ?? data['fechaCreacion']),
    );
  }

  String _resumen(String texto) =>
      texto.length <= 150 ? texto : '${texto.substring(0, 147)}…';

  String _texto(Object? valor) => valor?.toString() ?? '';

  int _numero(Object? valor) => valor is num ? valor.toInt() : 0;

  DateTime _fecha(Object? valor) {
    if (valor is Timestamp) return valor.toDate();
    if (valor is DateTime) return valor;
    if (valor is String) return DateTime.tryParse(valor) ?? DateTime.now();
    return DateTime.now();
  }

  DateTime _conHora(DateTime fecha, Object? horaValor) {
    final hora = _texto(horaValor).split(':');
    if (hora.length < 2) return fecha;
    final h = int.tryParse(hora[0]) ?? 0;
    final m = int.tryParse(hora[1]) ?? 0;
    return DateTime(fecha.year, fecha.month, fecha.day, h, m);
  }
}
