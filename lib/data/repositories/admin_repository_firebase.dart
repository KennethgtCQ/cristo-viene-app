import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../services/foto_miembro.dart';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'contenido_repository.dart' show Pagina;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/admin_registro.dart';
import '../services/admin_service.dart';
import '../services/contenido_service.dart';
import 'admin_repository.dart';

class AdminRepositoryFirebase implements AdminRepository {
  AdminRepositoryFirebase(this._service);
  final AdminService _service;
  FirebaseFirestore get _db => _service.db;

  Future<List<AdminRegistro>> _load(
    String collection, {
    String? orderBy,
    bool descending = false,
    String? field,
    Object? equals,
    int limit = 100,
  }) async {
    Query<Map<String, dynamic>> query = _db.collection(collection);
    if (field != null) query = query.where(field, isEqualTo: equals);
    if (orderBy != null) query = query.orderBy(orderBy, descending: descending);
    final snapshot = await query.limit(limit).get();
    return snapshot.docs
        .map((doc) => AdminRegistro(id: doc.id, datos: doc.data()))
        .toList();
  }

  @override
  Future<List<AdminRegistro>> usuarios() =>
      _load('usuarios', orderBy: 'nombre');
  @override
  Future<Map<String, String>> categoriasMinisterios() =>
      ContenidoService(_db).categoriasMinisterios();
  @override
  Future<List<AdminRegistro>> ministerios() =>
      _load('ministerios', orderBy: 'nombre');
  @override
  Future<List<AdminRegistro>> publicacionesRevision() => _load(
    'boletin',
    field: 'estado',
    equals: 'enRevision',
    orderBy: 'fechaEnvioRevision',
    limit: 100,
  );
  @override
  Future<List<AdminRegistro>> publicacionesPublicadas() => _load(
    'boletin',
    field: 'estado',
    equals: 'publicada',
    orderBy: 'fechaPublicacion',
    descending: true,
    limit: 100,
  );
  @override
  Future<List<AdminRegistro>> eventos() =>
      _load('eventos', orderBy: 'fecha', descending: true);
  @override
  Future<List<AdminRegistro>> iniciativas() =>
      _load('iniciativas', orderBy: 'orden');
  @override
  Future<List<AdminRegistro>> bancos() =>
      _load('bancosSinpe', orderBy: 'orden');
  @override
  Future<int> totalUsuarios() async =>
      (await _db.collection('usuarios').count().get()).count ?? 0;
  @override
  Future<void> confirmarOfrenda(String id) async {
    await FirebaseFunctions.instance.httpsCallable('confirmarOfrenda').call({
      'id': id,
    });
  }

  Future<Pagina<AdminRegistro>> _pagina(
    Query<Map<String, dynamic>> consulta,
  ) async {
    final docs = (await consulta.limit(25).get()).docs;
    return Pagina(
      [for (final d in docs) AdminRegistro(id: d.id, datos: d.data())],
      docs.length == 25
          ? () => _pagina(consulta.startAfterDocument(docs.last))
          : null,
    );
  }

  @override
  Future<Pagina<AdminRegistro>> paginaUsuarios() =>
      _pagina(_db.collection('usuarios').orderBy('nombre'));

  @override
  Future<Pagina<AdminRegistro>> miembros({
    required String buscar,
    String? evento,
    DateTime? desde,
    DateTime? hasta,
  }) {
    Query<Map<String, dynamic>> q = evento == null
        ? _db.collection('miembros')
        : _db
              .collectionGroup('formulariosMiembro')
              .where('idEvento', isEqualTo: evento);
    final texto = buscar
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[áä]'), 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll(RegExp('[úü]'), 'u')
        .replaceAll('ñ', 'n');
    if (texto.isNotEmpty) {
      final clave = RegExp(r'^[+0-9 ()-]+$').hasMatch(texto)
          ? texto.replaceAll(RegExp(r'\D'), '')
          : texto;
      q = q.where('prefijos', arrayContains: clave);
    }
    if (desde != null) {
      q = q.where('fechaCreacion', isGreaterThanOrEqualTo: desde);
    }
    if (hasta != null) {
      q = q.where(
        'fechaCreacion',
        isLessThan: DateTime(hasta.year, hasta.month, hasta.day + 1),
      );
    }
    return _pagina(q.orderBy('fechaCreacion', descending: true));
  }

  @override
  Future<Pagina<AdminRegistro>> formularios(String uid) => _pagina(
    _db
        .collection('miembros')
        .doc(uid)
        .collection('formulariosMiembro')
        .orderBy('fechaCreacion', descending: true),
  );

  @override
  Future<Pagina<AdminRegistro>> eventosMembresia() =>
      _pagina(_db.collection('eventos').where('membresia', isEqualTo: true));

  @override
  Future<Uint8List?> fotoMiembro(String ruta) async {
    final cliente = http.Client();
    try {
      return await descargarFotoMiembro(
        bucket: FirebaseStorage.instance.ref().bucket,
        ruta: ruta,
        sesion: () async {
          final usuario = FirebaseAuth.instance.currentUser;
          if (usuario == null) return null;
          return usuario.getIdToken();
        },
        cliente: cliente,
      ).timeout(const Duration(seconds: 20));
    } finally {
      cliente.close();
    }
  }

  @override
  Future<List<AdminRegistro>> autorizacionesParentales() async {
    final respuesta = await FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable('listarAutorizacionesParentales')
        .call<List<dynamic>>();
    return respuesta.data.map((item) {
      final datos = Map<String, dynamic>.from(item as Map);
      return AdminRegistro(id: datos['id'] as String, datos: datos);
    }).toList();
  }

  @override
  Future<void> revisarAutorizacionParental(
    AdminRegistro solicitud, {
    required bool aprobar,
    String? metodo,
  }) async {
    await FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable('revisarAutorizacionParental')
        .call({
          'id': solicitud.id,
          'idSolicitud': solicitud.texto('idSolicitud'),
          'aprobar': aprobar,
          'metodo': metodo,
        });
  }

  @override
  Future<Pagina<AdminRegistro>> paginaOfrendas() =>
      _pagina(_db.collection('ofrendas').orderBy('fecha', descending: true));
  @override
  Future<List<AdminRegistro>> categorias() =>
      _load('categorias', orderBy: 'nombre');
  @override
  Future<Pagina<AdminRegistro>> paginaLogs() =>
      _pagina(_db.collection('logs').orderBy('fecha', descending: true));

  @override
  Future<void> actualizarUsuario({
    required String uid,
    required String rol,
    required bool activo,
  }) async {
    if (!const {'usuario', 'lider', 'editor', 'admin'}.contains(rol)) {
      throw ArgumentError.value(rol, 'rol');
    }
    await _db.collection('usuarios').doc(uid).update({
      'idRol': rol,
      'activo': activo,
      'idUsuarioActualizacion': _service.uid,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> guardarMinisterio({
    String? id,
    required Map<String, dynamic> datos,
    Map<String, Uint8List> imagenes = const {},
  }) async {
    final ref = id == null
        ? _db.collection('ministerios').doc()
        : _db.collection('ministerios').doc(id);
    final valores = Map<String, dynamic>.of(datos);
    final version = _db.collection('ministerios').doc().id;
    for (final campo in ['imagenFondo', 'logo']) {
      final bytes = imagenes[campo];
      if (bytes == null) continue;
      final archivo = FirebaseStorage.instance.ref(
        'ministerios/${ref.id}/$campo-$version.png',
      );
      await archivo.putData(bytes, SettableMetadata(contentType: 'image/png'));
      valores[campo] = await archivo.getDownloadURL();
    }
    await ref.set({
      ...valores,
      'idUsuarioActualizacion': _service.uid,
      'fechaActualizacion': FieldValue.serverTimestamp(),
      if (id == null) 'fechaCreacion': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> desactivarMinisterio(String id) async {
    await _db.collection('ministerios').doc(id).update({
      'activo': false,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> resolverPublicacion({
    required String id,
    required bool aprobar,
    String motivo = '',
  }) async {
    if (!aprobar && motivo.trim().isEmpty) {
      throw ArgumentError('Indica al editor qué debe corregir.');
    }
    final ref = _db.collection('boletin').doc(id);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (!snapshot.exists || data == null || data['estado'] != 'enRevision') {
        throw StateError('La publicación ya no está en revisión.');
      }
      final common = <String, dynamic>{
        'idAdminAprobador': _service.uid,
        'idUsuarioActualizacion': _service.uid,
        'fechaAprobacion': FieldValue.serverTimestamp(),
        'fechaActualizacion': FieldValue.serverTimestamp(),
      };
      if (!aprobar) {
        transaction.update(ref, {
          ...common,
          'estado': 'borrador',
          'motivoRechazo': motivo.trim(),
        });
        return;
      }
      final esCambio = data['esSolicitudCambio'] == true;
      final idOriginal = data['idBoletinOriginal'];
      if (esCambio) {
        if (idOriginal is! String || idOriginal.isEmpty) {
          throw StateError('Falta la publicación original del cambio.');
        }
        final originalRef = _db.collection('boletin').doc(idOriginal);
        final original = await transaction.get(originalRef);
        if (!original.exists || original.data()?['estado'] != 'publicada') {
          throw StateError('La publicación original ya no está disponible.');
        }
        transaction.update(originalRef, {
          'estado': 'archivada',
          'fechaArchivado': FieldValue.serverTimestamp(),
          'fechaActualizacion': FieldValue.serverTimestamp(),
        });
      }
      transaction.update(ref, {
        ...common,
        'estado': 'publicada',
        'fechaPublicacion': FieldValue.serverTimestamp(),
        'motivoRechazo': null,
      });
    });
  }

  @override
  Future<void> archivarPublicacion(String id) async {
    await _db.collection('boletin').doc(id).update({
      'estado': 'archivada',
      'idUsuarioActualizacion': _service.uid,
      'fechaArchivado': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> guardarEvento({
    String? id,
    required Map<String, dynamic> datos,
    Uint8List? portada,
  }) async {
    final ref = id == null
        ? _db.collection('eventos').doc()
        : _db.collection('eventos').doc(id);
    String? portadaUrl;
    if (portada != null) {
      final version = _db.collection('eventos').doc().id;
      final archivo = FirebaseStorage.instance.ref(
        'eventos/${ref.id}/portada-$version.png',
      );
      await archivo.putData(
        portada,
        SettableMetadata(contentType: 'image/png'),
      );
      portadaUrl = await archivo.getDownloadURL();
    }
    final value = <String, dynamic>{
      ...datos,
      'imagenPortada': ?portadaUrl,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      value['idAutor'] = _service.uid;
      value['fechaCreacion'] = FieldValue.serverTimestamp();
      await ref.set(value);
    } else {
      value.remove('idAutor');
      value.remove('contadorAsistentes');
      await ref.set(value, SetOptions(merge: true));
    }
  }

  @override
  Future<void> cancelarEvento(String id) async {
    await _db.collection('eventos').doc(id).update({
      'activo': false,
      'idUsuarioActualizacion': _service.uid,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> guardarIniciativa({
    String? id,
    required Map<String, dynamic> datos,
  }) => _guardar('iniciativas', id, datos);

  @override
  Future<void> guardarBanco({
    String? id,
    required Map<String, dynamic> datos,
  }) => _guardar('bancosSinpe', id, datos);

  @override
  Future<void> guardarCategoria({
    String? id,
    required Map<String, dynamic> datos,
  }) => _guardar('categorias', id, datos);

  Future<void> _guardar(
    String collection,
    String? id,
    Map<String, dynamic> datos,
  ) async {
    final value = <String, dynamic>{
      ...datos,
      'idUsuarioActualizacion': _service.uid,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      value['fechaCreacion'] = FieldValue.serverTimestamp();
      await _db.collection(collection).add(value);
    } else {
      await _db
          .collection(collection)
          .doc(id)
          .set(value, SetOptions(merge: true));
    }
  }
}
