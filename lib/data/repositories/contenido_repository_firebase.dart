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

  Future<Pagina<T>> _pagina<T>(
    Query<Map<String, dynamic>> consulta,
    T Function(DocumentSnapshot<Map<String, dynamic>>) convertir,
  ) async {
    final docs = (await consulta.limit(20).get()).docs;
    return Pagina(
      docs.map(convertir).toList(),
      docs.length < 20
          ? null
          : () => _pagina(consulta.startAfterDocument(docs.last), convertir),
    );
  }

  @override
  Future<Pagina<Evento>> paginaEventos(bool pasados) {
    final ahora = DateTime.now();
    final dia = DateTime(ahora.year, ahora.month, ahora.day);
    final q = FirebaseFirestore.instance
        .collection('eventos')
        .where('activo', isEqualTo: true);
    return _pagina(
      pasados
          ? q
                .where(
                  'fecha',
                  isLessThan: DateTime(dia.year, dia.month, dia.day + 1),
                )
                .orderBy('fecha', descending: true)
          : q.where('fecha', isGreaterThanOrEqualTo: dia).orderBy('fecha'),
      _evento,
    );
  }

  @override
  Future<Map<String, String>> categoriasMinisterios() =>
      _contenido.categoriasMinisterios();

  @override
  Stream<bool> hayAvisosSinLeer() => FirebaseFirestore.instance
      .collection('usuarios')
      .doc(_uid)
      .collection('notificaciones')
      .where('leida', isEqualTo: false)
      .limit(1)
      .snapshots()
      .map((pagina) => pagina.docs.isNotEmpty)
      .distinct();

  @override
  Future<Pagina<Notificacion>> paginaAvisos() => _pagina(
    FirebaseFirestore.instance
        .collection('usuarios')
        .doc(_uid)
        .collection('notificaciones')
        .orderBy('fechaActualizacion', descending: true),
    _notificacion,
  );
  @override
  Future<Pagina<Peticion>> paginaPropias() {
    final db = FirebaseFirestore.instance;
    final peticiones = db.collection('peticionesOracion');
    Future<Pagina<Peticion>> cargar(
      Query<Map<String, dynamic>>? propias,
      Query<Map<String, dynamic>>? autorias,
    ) async {
      final directas = await propias?.limit(10).get();
      final indices = await autorias?.limit(10).get();
      final privadas = await Future.wait([
        for (final doc
            in indices?.docs ?? <QueryDocumentSnapshot<Map<String, dynamic>>>[])
          peticiones.doc(doc.id).get(),
      ]);
      final items = [
        if (directas != null) ...directas.docs.map(_peticion),
        ...privadas.where((d) => d.exists).map(_peticion),
      ];
      final masPropias = directas?.size == 10
          ? propias!.startAfterDocument(directas!.docs.last)
          : null;
      final masAutorias = indices?.size == 10
          ? autorias!.startAfterDocument(indices!.docs.last)
          : null;
      return Pagina(
        items,
        masPropias == null && masAutorias == null
            ? null
            : () => cargar(masPropias, masAutorias),
      );
    }

    return cargar(
      peticiones
          .where('idAutor', isEqualTo: _uid)
          .orderBy('fechaCreacion', descending: true),
      db
          .collection('autoriasPeticiones')
          .where('uid', isEqualTo: _uid)
          .orderBy(FieldPath.documentId),
    );
  }

  @override
  Future<Pagina<Publicacion>> paginaBoletin() => _pagina(
    FirebaseFirestore.instance
        .collection('boletin')
        .where('estado', isEqualTo: 'publicada')
        .orderBy('fechaPublicacion', descending: true),
    _publicacion,
  );
  @override
  Future<Pagina<Peticion>> paginaOraciones() =>
      _pagina(_contenido.peticionesActivas(), _peticion);
  final _noticiasInicio = _CacheInicio<Publicacion>();
  final _eventosInicio = _CacheInicio<Evento>();
  @override
  Future<List<Publicacion>> noticiasInicio({bool actualizar = false}) =>
      _noticiasInicio.obtener(
        _auth.uidActual,
        () async => (await _contenido.publicaciones(limite: 2))
            .map(_publicacion)
            .toList(),
        actualizar: actualizar,
      );
  @override
  Future<List<Evento>> eventosInicio() =>
      _eventosInicio.obtener(_auth.uidActual, _proximos);
  Future<List<Evento>> _proximos() async {
    final hoy = DateTime.now();
    final consulta = FirebaseFirestore.instance
        .collection('eventos')
        .where('activo', isEqualTo: true)
        .where(
          'fecha',
          isGreaterThanOrEqualTo: DateTime(hoy.year, hoy.month, hoy.day),
        )
        .orderBy('fecha');
    Query<Map<String, dynamic>> pagina = consulta;
    final candidatos = <Evento>[];
    while (true) {
      final docs = (await pagina.limit(12).get()).docs;
      for (final doc in docs) {
        final e = _evento(doc);
        if (candidatos.isNotEmpty &&
            DateUtils.dateOnly(e.inicio)
                .isAfter(DateUtils.dateOnly(candidatos.first.inicio))) {
          candidatos.sort((a, b) => a.inicio.compareTo(b.inicio));
          return candidatos.take(1).toList();
        }
        if (e.esProximo) candidatos.add(e);
      }
      if (docs.length < 12) break;
      pagina = consulta.startAfterDocument(docs.last);
    }
    candidatos.sort((a, b) => a.inicio.compareTo(b.inicio));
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
  Future<String> solicitarMembresia(String idEvento, Map<String, dynamic> datos) async {
    final respuesta = await FirebaseFunctions.instance
        .httpsCallable('solicitarMembresia')
        .call({...datos, 'idEvento': idEvento});
    return respuesta.data['telefono'] as String;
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
  Future<Pagina<Predica>> predicas(String consulta) =>
      _paginaPredicas(consulta, 0);

  Future<Pagina<Predica>> _paginaPredicas(String consulta, int inicio) async {
    final usuario = _auth.uidActual;
    final prefs = await SharedPreferences.getInstance();
    final prefijo = consulta.isEmpty ? 'paginaPredicas' : 'busquedaPredicas';
    final clave = '$prefijo.$usuario.$inicio';
    final guardado = prefs.getString(clave);
    Map? datos;
    if (guardado != null) {
      try {
        final copia = jsonDecode(guardado);
        if (copia is Map &&
            copia['vence'] is num &&
            copia['predicas'] is List &&
            copia['consulta'] == consulta) {
          datos = copia;
        }
      } on FormatException {
        await prefs.remove(clave);
      }
    }
    if (datos == null ||
        datos['vence'] <= DateTime.now().millisecondsSinceEpoch) {
      try {
        final respuesta = await FirebaseFunctions.instance
            .httpsCallable(
              'catalogoPredicasSoundCloud',
              options: HttpsCallableOptions(
                timeout: const Duration(seconds: 125),
              ),
            )
            .call<Map<String, dynamic>>({
              'inicio': inicio,
              'consulta': consulta,
            });
        datos = respuesta.data;
        await prefs.setString(
          clave,
          jsonEncode({...respuesta.data, 'consulta': consulta}),
        );
        if (inicio == 0 &&
            consulta.isEmpty &&
            prefs.containsKey('catalogoPredicas.$usuario')) {
          await prefs.remove('catalogoPredicas.$usuario');
        }
      } on FirebaseFunctionsException catch (e) {
        if (datos == null ||
            !['unavailable', 'deadline-exceeded'].contains(e.code)) {
          rethrow;
        }
      }
    }
    final lista = _decodificarPredicas(datos['predicas'] as List);
    return Pagina(
      lista,
      datos['hayMas'] == true && lista.isNotEmpty
          ? () => _paginaPredicas(consulta, inicio + lista.length)
          : null,
    );
  }

  List<Predica> _decodificarPredicas(List predicas) {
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
    return docs.map((doc) => _ministerio(doc, const [])).toList();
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
    final eventos = (await _contenido.eventos(
      ministerio: id,
    )).map(_evento).toList()..sort((a, b) => a.inicio.compareTo(b.inicio));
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
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(_uid)
        .collection('notificaciones')
        .doc(id)
        .update({'leida': true});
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
  Future<Map<String, dynamic>> estadisticas(
    String coleccion,
    String id,
  ) async =>
      (await FirebaseFirestore.instance
              .collection(coleccion)
              .doc(id)
              .collection('estadisticas')
              .doc('totales')
              .get())
          .data() ??
      {};
  @override
  Future<bool> reaccion(String coleccion, String id) async =>
      (await _reaccion(coleccion, id).get()).exists;
  @override
  Future<void> reaccionar(String coleccion, String id, bool activar) async {
    final ref = _reaccion(coleccion, id);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      if ((await tx.get(ref)).exists == activar) return;
      if (activar) {
        tx.set(ref, {
          if (coleccion != 'boletin')
            'fechaCreacion': FieldValue.serverTimestamp(),
        });
      } else {
        tx.delete(ref);
      }
    });
  }

  Comentario _comentario(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final nombre = _texto(data['autorNombre']).trim();
    return Comentario(
      id: doc.id,
      texto: _texto(data['texto']),
      idAutor: _texto(data['idAutor']),
      autor: nombre.isEmpty ? 'Usuario' : nombre,
      autorFotoUrl: _texto(data['autorFotoUrl']).trim(),
      fecha: _fecha(data['fechaCreacion']),
      idPadre: data['idPadre'] as String?,
      idRaiz: data['idRaiz'] as String?,
      mencion: data['mencion'] as String?,
    );
  }

  @override
  Future<Pagina<Comentario>> paginaComentarios(String coleccion, String id) {
    final ref = _hijos(coleccion, id, 'comentarios');
    final conocidos = <String>{};
    // Una respuesta reciente puede pertenecer a un hilo de otra página.
    Future<Pagina<Comentario>> agrupar(Pagina<Comentario> pagina) async {
      final items = pagina.items;
      final faltantes =
          items
              .map((c) => c.idRaiz)
              .whereType<String>()
              .where((raiz) => raiz.isNotEmpty && !raiz.contains('/'))
              .toSet()
            ..removeAll(conocidos)
            ..removeAll(items.map((c) => c.id));
      if (faltantes.isNotEmpty) {
        final raices = await ref
            .where(FieldPath.documentId, whereIn: faltantes.toList())
            .get();
        items.addAll(raices.docs.map(_comentario));
      }
      conocidos.addAll(items.map((c) => c.id));
      final siguiente = pagina.siguiente;
      return Pagina(
        items,
        siguiente == null ? null : () async => agrupar(await siguiente()),
      );
    }

    return _pagina(
      ref.orderBy('fechaCreacion', descending: true),
      _comentario,
    ).then(agrupar);
  }

  @override
  Future<Comentario> comentar(
    String coleccion,
    String id,
    String texto, {
    Comentario? respuestaA,
  }) async {
    final uid = _uid;
    final perfil = await _contenido.obtenerPerfil(uid);
    final nombre = [
      _texto(perfil?['nombre']),
      _texto(perfil?['primerApellido']),
    ].join(' ').trim();
    final raiz = respuestaA?.idRaiz ?? respuestaA?.id;
    final foto = _texto(perfil?['fotoUrl']).trim();
    final comentario = await _hijos(coleccion, id, 'comentarios').add({
      'idAutor': uid,
      'autorNombre': nombre,
      'autorFotoUrl': foto,
      'texto': texto.trim(),
      'fechaCreacion': FieldValue.serverTimestamp(),
      if (respuestaA != null) ...{
        'idPadre': respuestaA.id,
        'idRaiz': raiz,
        'mencion': respuestaA.autor,
      },
    });
    return Comentario(
      id: comentario.id,
      texto: texto.trim(),
      idAutor: uid,
      autor: nombre.isEmpty ? 'Usuario' : nombre,
      autorFotoUrl: foto,
      fecha: DateTime.now(),
      idPadre: respuestaA?.id,
      idRaiz: raiz,
      mencion: respuestaA?.autor,
    );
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
      membresia: data['membresia'] == true,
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
    final portada = _texto(data['imagenFondo']);
    final logo = _texto(data['logo']);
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
      imagenUrl: portada.isEmpty ? logo : portada,
      logoUrl: logo,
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
      autorFotoUrl: _texto(data['autorFotoUrl']),
      imagenAdicional: _texto(data['imagenAdicional']),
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
      activa: data['visibilidad'] != 'archivada',
      autor: anonima ? '' : _texto(data['autorNombre']),
      idAutor: anonima ? '' : _texto(data['idAutor']),
      autorFotoUrl: anonima ? '' : _texto(data['autorFotoUrl']).trim(),
      anonima: anonima,
      texto: _texto(data['texto']),
      fecha: _fecha(data['fechaCreacion']),
      oraciones: _numero(data['contadorOraciones']),
      comentarios: _numero(data['contadorComentarios']),
      titulo: _texto(data['titulo']),
    );
  }

  Notificacion _notificacion(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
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

class _CacheInicio<T> {
  String? usuario;
  List<T>? datos;
  DateTime? vence;
  Future<List<T>>? pendiente;
  Future<List<T>> obtener(
    String? uid,
    Future<List<T>> Function() cargar, {
    bool actualizar = false,
  }) {
    if (usuario != uid) {
      usuario = uid;
      datos = null;
      vence = null;
      pendiente = null;
    }
    if (!actualizar && datos != null && DateTime.now().isBefore(vence!)) {
      return Future.value(datos);
    }
    return pendiente ??= cargar()
        .then((lista) {
          if (usuario == uid) {
            datos = lista;
            vence = DateTime.now().add(const Duration(minutes: 2));
          }
          return lista;
        })
        .onError<FirebaseException>((error, pila) {
          if (usuario == uid &&
              datos != null &&
              ['unavailable', 'deadline-exceeded'].contains(error.code)) {
            return datos!;
          }
          Error.throwWithStackTrace(error, pila);
        })
        .whenComplete(() {
          if (usuario == uid) pendiente = null;
        });
  }
}
