import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/contenido.dart';

/// Consultas de contenido público y peticiones del usuario autenticado.
class ContenidoService {
  ContenidoService(this._firestore);

  final FirebaseFirestore _firestore;

  Future<Map<String, String>> categoriasMinisterios() async {
    final resultado = await _firestore
        .collection('categorias')
        .where('tipo', isEqualTo: 'ministerio')
        .get();
    final categorias = <MapEntry<String, String>>[];
    for (final doc in resultado.docs) {
      final datos = doc.data();
      final nombre = datos['nombre'];
      if (datos['activo'] != false &&
          nombre is String &&
          nombre.trim().isNotEmpty) {
        categorias.add(MapEntry(doc.id, nombre.trim()));
      }
    }
    categorias.sort(
      (a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()),
    );
    return Map.fromEntries(categorias);
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> evento(String id) =>
      _firestore.collection('eventos').doc(id).get();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> eventos({
    String? ministerio,
  }) async =>
      (await (ministerio == null
                  ? _firestore.collection('eventos')
                  : _firestore
                        .collection('eventos')
                        .where('idMinisterio', isEqualTo: ministerio))
              .where('activo', isEqualTo: true)
              .get())
          .docs;

  Future<String?> estadoAsistenciaEvento(String idEvento, String uid) async {
    final registro = await _firestore
        .collection('eventos')
        .doc(idEvento)
        .collection('asistentes')
        .doc(uid)
        .get();
    return registro.data()?['estado'] as String?;
  }

  Future<void> cambiarAsistenciaEvento({
    required String idEvento,
    required String uid,
    required String estado,
  }) async {
    if (!const {'confirmado', 'cancelado', 'interesado'}.contains(estado)) {
      throw ArgumentError.value(estado, 'estado');
    }
    final evento = _firestore.collection('eventos').doc(idEvento);
    final asistente = evento.collection('asistentes').doc(uid);
    await _firestore.runTransaction((tx) async {
      final snapshotEvento = await tx.get(evento);
      final snapshotAsistente = await tx.get(asistente);
      final datosEvento = snapshotEvento.data();
      final datosAsistente = snapshotAsistente.data();
      if (!snapshotEvento.exists || datosEvento?['activo'] != true) {
        throw StateError('Este evento ya no está disponible.');
      }
      final anterior = datosAsistente?['estado'];
      final antesConfirmado = anterior == 'confirmado';
      final ahoraConfirmado = estado == 'confirmado';
      final valorContador = datosEvento?['contadorAsistentes'];
      final contador = valorContador is num ? valorContador.toInt() : 0;
      if (contador < (antesConfirmado ? 1 : 0)) {
        throw StateError('El contador del evento no es válido.');
      }
      if (anterior == estado) return;
      tx.set(asistente, {
        'estado': estado,
        if (!snapshotAsistente.exists)
          'fechaCreacion': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (antesConfirmado != ahoraConfirmado) {
        tx.update(evento, {
          'contadorAsistentes': contador + (ahoraConfirmado ? 1 : -1),
        });
      }
    });
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  ministerios() async =>
      (await _firestore
              .collection('ministerios')
              .where('activo', isEqualTo: true)
              .where('publico', isEqualTo: true)
              .get())
          .docs;

  Future<DocumentSnapshot<Map<String, dynamic>>> ministerio(String id) =>
      _firestore.collection('ministerios').doc(id).get();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> publicaciones({
    int limite = 50,
  }) async =>
      (await _firestore
              .collection('boletin')
              .where('estado', isEqualTo: 'publicada')
              .orderBy('fechaPublicacion', descending: true)
              .limit(limite)
              .get())
          .docs;

  Future<DocumentSnapshot<Map<String, dynamic>>> publicacion(String id) =>
      _firestore.collection('boletin').doc(id).get();

  Query<Map<String, dynamic>> peticionesActivas() => _firestore
      .collection('peticionesOracion')
      .where('visibilidad', isEqualTo: 'publica')
      .where(
        Filter.or(
          Filter('esAnonima', isEqualTo: false),
          Filter('idAutor', isNull: true),
        ),
      )
      .where(
        'fechaCreacion',
        isGreaterThan: Timestamp.fromDate(
          DateTime.now().toUtc().subtract(Peticion.vigencia),
        ),
      )
      .orderBy('fechaCreacion', descending: true);

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  peticiones() async => (await peticionesActivas().limit(50).get()).docs;

  Future<List<DocumentSnapshot<Map<String, dynamic>>>> misPeticiones(
    String uid,
  ) async {
    final peticiones = _firestore.collection('peticionesOracion');
    final propias = await peticiones.where('idAutor', isEqualTo: uid).get();
    final autorias = await _firestore
        .collection('autoriasPeticiones')
        .where('uid', isEqualTo: uid)
        .get();
    final anonimas = await Future.wait(
      autorias.docs.map((a) => peticiones.doc(a.id).get()),
    );
    final todas = [
      ...propias.docs.cast<DocumentSnapshot<Map<String, dynamic>>>(),
      ...anonimas.where((doc) => doc.exists),
    ];
    return todas..sort(
      (a, b) => (b.get('fechaCreacion') as Timestamp).compareTo(
        a.get('fechaCreacion') as Timestamp,
      ),
    );
  }

  Future<void> crearPeticion(Map<String, dynamic> datos) async {
    final peticion = _firestore.collection('peticionesOracion').doc();
    final lote = _firestore.batch();
    if (datos['esAnonima'] == true) {
      lote.set(_firestore.collection('autoriasPeticiones').doc(peticion.id), {
        'uid': datos['idAutor'],
      });
      datos = {...datos, 'idAutor': null};
    }
    lote.set(peticion, datos);
    await lote.commit();
  }

  Future<Map<String, dynamic>?> obtenerPerfil(String uid) async =>
      (await _firestore.collection('usuarios').doc(uid).get()).data();

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> notificaciones(
    String uid,
  ) async =>
      (await _firestore
              .collection('usuarios')
              .doc(uid)
              .collection('notificaciones')
              .orderBy('fechaActualizacion', descending: true)
              .limit(50)
              .get())
          .docs;
}
