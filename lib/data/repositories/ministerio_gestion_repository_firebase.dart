import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ministerio_gestion.dart';
import '../services/ministerio_gestion_service.dart';
import 'ministerio_gestion_repository.dart';

class MinisterioGestionRepositoryFirebase
    implements MinisterioGestionRepository {
  MinisterioGestionRepositoryFirebase(this._db, this._service);

  final FirebaseFirestore _db;
  final MinisterioGestionService _service;

  @override
  Future<List<MinisterioGestion>> ministeriosAsignados() async {
    final snapshot = await _db
        .collection('ministerios')
        .where('idLider', isEqualTo: _service.uid)
        .limit(25)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return MinisterioGestion(
        id: doc.id,
        nombre: _string(data['nombre']),
        descripcion: _string(data['descripcion']),
        activo: data['activo'] == true,
      );
    }).toList();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _todas(
    Query<Map<String, dynamic>> base,
  ) async {
    final resultado = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    var pagina = base;
    while (true) {
      final docs = (await pagina.limit(100).get()).docs;
      resultado.addAll(docs);
      if (docs.length < 100) return resultado;
      pagina = base.startAfterDocument(docs.last);
    }
  }

  @override
  Future<List<MiembroMinisterio>> miembros(String idMinisterio) async {
    final docs = await _todas(
      _service.miembros(idMinisterio).orderBy('nombre'),
    );
    return docs.map((doc) {
      final data = doc.data();
      return MiembroMinisterio(
        id: doc.id,
        nombre: _string(data['nombre']),
        primerApellido: _string(data['primerApellido']),
        tipo: _string(data['tipo'], fallback: 'adulto'),
        rol: _string(data['rol'], fallback: 'miembro'),
        estado: _string(data['estado'], fallback: 'pendiente'),
        idUsuario: data['idUsuario'] as String?,
        fotoUrl: data['fotoUrl'] as String?,
        fechaIngreso: _date(data['fechaIngreso']),
        fechaSolicitud: _date(data['fechaSolicitud']),
      );
    }).toList();
  }

  @override
  Future<void> agregarMiembro({
    required String idMinisterio,
    required String nombre,
    required String primerApellido,
    required String tipo,
  }) async {
    await _service.miembros(idMinisterio).add({
      'idUsuario': null,
      'nombre': nombre.trim(),
      'primerApellido': primerApellido.trim(),
      'tipo': tipo,
      'fotoUrl': null,
      'rol': 'miembro',
      'estado': 'activo',
      'idMiembroFamilia': null,
      'fechaIngreso': FieldValue.serverTimestamp(),
      'fechaSolicitud': null,
      'aprobadoPor': _service.uid,
    });
  }

  @override
  Future<void> actualizarEstadoMiembro({
    required String idMinisterio,
    required String idMiembro,
    required String estado,
  }) async {
    if (!const {'activo', 'removido'}.contains(estado)) {
      throw ArgumentError.value(estado, 'estado');
    }
    await _service.miembros(idMinisterio).doc(idMiembro).update({
      'estado': estado,
      if (estado == 'activo') ...{
        'aprobadoPor': _service.uid,
        'fechaIngreso': FieldValue.serverTimestamp(),
      },
    });
  }

  @override
  Future<List<ReunionMinisterio>> reuniones(String idMinisterio) async {
    final snapshot = await _service
        .asistencia(idMinisterio)
        .orderBy('fecha', descending: true)
        .limit(30)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ReunionMinisterio(
        id: doc.id,
        titulo: _string(data['titulo']),
        registroCompleto: data['registroCompleto'] != false,
        fecha: _date(data['fecha']) ?? DateTime.now(),
        totalPresentes: _int(data['totalPresentes']),
        totalAusentes: _int(data['totalAusentes']),
        notas: _string(data['notas']),
      );
    }).toList();
  }

  @override
  Future<Map<String, AsistenciaMinisterio>> registrosAsistencia({
    required String idMinisterio,
    required String idReunion,
  }) async {
    final docs = await _todas(
      _service
          .asistencia(idMinisterio)
          .doc(idReunion)
          .collection('registros')
          .orderBy(FieldPath.documentId),
    );
    return {
      for (final doc in docs)
        doc.id: AsistenciaMinisterio(
          idMiembro: doc.id,
          nombre: _string(doc.data()['nombre']),
          presente: doc.data()['presente'] == true,
          justificacion: _string(doc.data()['justificacion']),
        ),
    };
  }

  @override
  Future<String> crearReunion({
    required String idMinisterio,
    required String titulo,
    required DateTime fecha,
    required List<AsistenciaMinisterio> asistencia,
  }) async {
    final referencia = _service.asistencia(idMinisterio).doc();
    await _guardarRegistros(referencia, titulo, fecha, asistencia, nueva: true);
    return referencia.id;
  }

  @override
  Future<void> guardarAsistencia({
    required String idMinisterio,
    required String idReunion,
    required List<AsistenciaMinisterio> asistencia,
  }) async {
    final referencia = _service.asistencia(idMinisterio).doc(idReunion);
    final reunion = await referencia.get();
    if (!reunion.exists) throw StateError('La reunión ya no existe.');
    final data = reunion.data()!;
    await _guardarRegistros(
      referencia,
      _string(data['titulo']),
      _date(data['fecha']) ?? DateTime.now(),
      asistencia,
      nueva: false,
    );
  }

  Future<void> _guardarRegistros(
    DocumentReference<Map<String, dynamic>> reunion,
    String titulo,
    DateTime fecha,
    List<AsistenciaMinisterio> registros, {
    required bool nueva,
  }) async {
    if (nueva) {
      await reunion.set({
        'fecha': Timestamp.fromDate(fecha),
        'titulo': titulo.trim(),
        'idLider': _service.uid,
        'totalPresentes': 0,
        'totalAusentes': 0,
        'notas': '',
        'fechaCreacion': FieldValue.serverTimestamp(),
        'registroCompleto': false,
      });
    }
    // Cada grupo respeta el presupuesto de lecturas de reglas y confirma su propio delta.
    for (var i = 0; i < registros.length; i += 6) {
      final grupo = registros.skip(i).take(6).toList();
      await _db.runTransaction((tx) async {
        final anteriores = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final r in grupo) {
          anteriores.add(
            await tx.get(reunion.collection('registros').doc(r.idMiembro)),
          );
        }
        var presentes = 0, ausentes = 0;
        for (var j = 0; j < grupo.length; j++) {
          final r = grupo[j], anterior = anteriores[j];
          final d = anterior.data();
          final justificacion = r.justificacion.trim();
          if (d != null &&
              d['presente'] == r.presente &&
              (d['justificacion'] ?? '') == justificacion) {
            continue;
          }
          if (d != null) {
            if (d['presente'] == true) {
              presentes--;
            } else {
              ausentes--;
            }
          }
          if (r.presente) {
            presentes++;
          } else {
            ausentes++;
          }
          tx.set(anterior.reference, {
            'nombre': r.nombre,
            'presente': r.presente,
            'justificacion': justificacion.isEmpty ? null : justificacion,
            'fechaRegistro': FieldValue.serverTimestamp(),
          });
        }
        if (presentes != 0 || ausentes != 0) {
          tx.update(reunion, {
            'totalPresentes': FieldValue.increment(presentes),
            'totalAusentes': FieldValue.increment(ausentes),
          });
        }
      });
    }
    await reunion.update({'registroCompleto': true});
  }

  @override
  Future<List<EventoMinisterio>> eventos(String idMinisterio) async {
    final snapshot = await _service.eventos(idMinisterio).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return EventoMinisterio(
        id: doc.id,
        titulo: _string(data['titulo']),
        fecha: _date(data['fecha']) ?? DateTime.now(),
        horaInicio: _string(data['horaInicio']),
        horaFin: _string(data['horaFin']),
        lugar: _string(data['lugar']),
        texto: _string(data['texto']),
        activo: data['activo'] == true,
      );
    }).toList();
  }

  @override
  Future<void> crearEvento({
    required String idMinisterio,
    required String titulo,
    required String texto,
    required String lugar,
    required DateTime fecha,
    required String horaInicio,
    required String horaFin,
    bool membresia = false,
  }) async {
    await _db.collection('eventos').add({
      'idAutor': _service.uid,
      'idMinisterio': idMinisterio,
      'idCategoria': null,
      'imagenPortada': '',
      'titulo': titulo.trim(),
      'texto': texto.trim(),
      'lugar': lugar.trim(),
      'fecha': Timestamp.fromDate(fecha),
      'horaInicio': horaInicio,
      'horaFin': horaFin,
      'membresia': membresia,
      'contadorAsistentes': 0,
      'activo': true,
      'fechaCreacion': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> cancelarEvento({
    required String idMinisterio,
    required String idEvento,
  }) async {
    await _db.collection('eventos').doc(idEvento).update({
      'activo': false,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  String _string(Object? value, {String fallback = ''}) =>
      value is String ? value : fallback;

  int _int(Object? value) => value is num ? value.toInt() : 0;

  DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
