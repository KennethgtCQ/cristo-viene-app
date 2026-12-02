import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/editor_publicacion.dart';
import '../services/editor_service.dart';
import 'editor_repository.dart';

class EditorRepositoryFirebase implements EditorRepository {
  EditorRepositoryFirebase(this._db, this._service);
  final FirebaseFirestore _db;
  final EditorService _service;

  @override
  Future<List<CategoriaEditor>> categorias() async {
    final snapshot = await _db
        .collection('categorias')
        .where('tipo', isEqualTo: 'boletin')
        .limit(50)
        .get();
    final categorias =
        snapshot.docs
            .where((doc) => doc.data()['activo'] != false)
            .map(
              (doc) => CategoriaEditor(
                id: doc.id,
                nombre: _texto(doc.data()['nombre']),
              ),
            )
            .where((categoria) => categoria.nombre.isNotEmpty)
            .toList()
          ..sort((a, b) => a.nombre.compareTo(b.nombre));
    return categorias;
  }

  @override
  Future<List<PublicacionEditor>> misPublicaciones() async {
    final snapshot = await _service.publicaciones
        .where('idAutor', isEqualTo: _service.uid)
        .orderBy('fechaActualizacion', descending: true)
        .limit(50)
        .get();
    return snapshot.docs.map((doc) => _desdeDoc(doc.id, doc.data())).toList();
  }

  @override
  Future<String> guardarBorrador({
    String? id,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  }) async {
    final now = FieldValue.serverTimestamp();
    final fields = <String, dynamic>{
      'idCategoria': categoria,
      'titulo': titulo.trim(),
      'texto': texto.trim(),
      'imagenPortada': imagenPortada.trim(),
      'fechaActualizacion': now,
    };
    if (id != null) {
      await _service.publicaciones.doc(id).update(fields);
      return id;
    }

    final profile = await _db.collection('usuarios').doc(_service.uid).get();
    final user = profile.data() ?? const <String, dynamic>{};
    final nombre = '${_texto(user['nombre'])} ${_texto(user['primerApellido'])}'
        .trim();
    final ref = await _service.publicaciones.add({
      'idAutor': _service.uid,
      'autorNombre': nombre,
      'autorFotoUrl': _texto(user['fotoUrl']),
      ...fields,
      'estado': 'borrador',
      'destacada': false,
      'esSolicitudCambio': false,
      'idBoletinOriginal': null,
      'motivoRechazo': null,
      'idAdminAprobador': null,
      'fechaEnvioRevision': null,
      'fechaAprobacion': null,
      'fechaPublicacion': null,
      'fechaArchivado': null,
      'contadorComentarios': 0,
      'contadorLikes': 0,
      'fechaCreacion': now,
    });
    return ref.id;
  }

  @override
  Future<void> enviarARevision(String id) async {
    await _service.publicaciones.doc(id).update({
      'estado': 'enRevision',
      'motivoRechazo': null,
      'fechaEnvioRevision': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> cancelarRevision(String id) async {
    await _service.publicaciones.doc(id).update({
      'estado': 'borrador',
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<String> crearSolicitudCambio({
    required String idOriginal,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  }) async {
    final originalRef = _service.publicaciones.doc(idOriginal);
    final solicitudRef = _service.publicaciones.doc();
    await _db.runTransaction((transaction) async {
      final original = await transaction.get(originalRef);
      final data = original.data();
      if (!original.exists ||
          data == null ||
          data['idAutor'] != _service.uid ||
          data['estado'] != 'publicada') {
        throw StateError('La publicación no está disponible para cambios.');
      }
      transaction.set(solicitudRef, {
        ...data,
        'idAutor': _service.uid,
        'idCategoria': categoria,
        'titulo': titulo.trim(),
        'texto': texto.trim(),
        'imagenPortada': imagenPortada.trim(),
        'estado': 'enRevision',
        'destacada': false,
        'esSolicitudCambio': true,
        'idBoletinOriginal': idOriginal,
        'motivoRechazo': null,
        'idAdminAprobador': null,
        'fechaEnvioRevision': FieldValue.serverTimestamp(),
        'fechaAprobacion': null,
        'fechaPublicacion': null,
        'fechaArchivado': null,
        'contadorComentarios': 0,
        'contadorLikes': 0,
        'fechaCreacion': FieldValue.serverTimestamp(),
        'fechaActualizacion': FieldValue.serverTimestamp(),
      });
    });
    return solicitudRef.id;
  }

  PublicacionEditor _desdeDoc(String id, Map<String, dynamic> data) =>
      PublicacionEditor(
        id: id,
        idAutor: _texto(data['idAutor']),
        autorNombre: _texto(data['autorNombre']),
        categoria: _texto(data['idCategoria']),
        titulo: _texto(data['titulo']),
        texto: _texto(data['texto']),
        imagenPortada: _texto(data['imagenPortada']),
        estado: _texto(data['estado']),
        esSolicitudCambio: data['esSolicitudCambio'] == true,
        idBoletinOriginal: data['idBoletinOriginal'] as String?,
        motivoRechazo: data['motivoRechazo'] as String?,
        fechaActualizacion: _fecha(data['fechaActualizacion']),
      );

  String _texto(Object? value) => value is String ? value : '';

  DateTime? _fecha(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
