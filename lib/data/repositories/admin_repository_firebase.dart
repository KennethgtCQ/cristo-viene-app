import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/admin_registro.dart';
import '../services/admin_service.dart';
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
  Future<List<AdminRegistro>> ofrendas() =>
      _load('ofrendas', orderBy: 'fecha', descending: true);
  @override
  Future<List<AdminRegistro>> categorias() =>
      _load('categorias', orderBy: 'nombre');
  @override
  Future<List<AdminRegistro>> logs() =>
      _load('logs', orderBy: 'fecha', descending: true);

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
  }) => _guardar('ministerios', id, datos);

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
  }) async {
    final ref = id == null
        ? _db.collection('eventos').doc()
        : _db.collection('eventos').doc(id);
    final value = <String, dynamic>{
      ...datos,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      value['idAutor'] = _service.uid;
      value['fechaCreacion'] = FieldValue.serverTimestamp();
      await ref.set(value);
    } else {
      value.remove('idAutor');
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
