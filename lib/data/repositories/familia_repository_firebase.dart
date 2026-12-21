import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/familia.dart';
import 'familia_repository.dart';

class FamiliaRepositoryFirebase implements FamiliaRepository {
  final db = FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;
  final seleccion = <String, String>{};
  Future<Map<String, dynamic>> _operar(Map<String, dynamic> datos) async =>
      Map<String, dynamic>.from(
        (await FirebaseFunctions.instance
                .httpsCallable('gestionarFamilia')
                .call(datos))
            .data,
      );
  Future<List<String>> familias() async =>
      (await db
              .collection('usuarios')
              .doc(uid)
              .collection('familias')
              .where('estado', isEqualTo: 'activo')
              .get())
          .docs
          .map((d) => d.id)
          .toList();
  Future<List<String>> invitaciones() async =>
      (await db
              .collection('usuarios')
              .doc(uid)
              .collection('invitaciones')
              .where('estado', isEqualTo: 'pendiente')
              .get())
          .docs
          .map((d) => d.id)
          .toList();
  void elegir(String id) => seleccion[uid] = id;
  Future<void> crear() async =>
      elegir((await _operar({'accion': 'crear'}))['id']);
  Future<void> responder(String id, bool aceptar) async {
    await _operar({'accion': 'responder', 'familia': id, 'aceptar': aceptar});
    if (aceptar) elegir(id);
  }

  Future<DocumentReference<Map<String, dynamic>>> _ref() async {
    final id = seleccion[uid] ?? (await familias()).firstOrNull;
    if (id == null) throw StateError('Selecciona o crea una familia.');
    return db.collection('familias').doc(id);
  }

  @override
  Future<List<MiembroFamilia>> miembros() async {
    final docs = await (await _ref())
        .collection('miembros')
        .where('estado', isEqualTo: 'activo')
        .get();
    return docs.docs.map((d) {
      final v = d.data();
      return MiembroFamilia(
        id: d.id,
        nombre: v['nombre'] ?? '',
        relacion: v['relacion'] ?? '',
        telefono: v['telefono'] ?? '',
        correo: v['correoElectronico'] ?? '',
        fotoUrl: v['fotoUrl'] ?? '',
      );
    }).toList();
  }

  @override
  Future<DireccionHogar> direccion() async {
    final perfil = await db.collection('usuarios').doc(uid).get();
    var d = perfil.data()?['direccion'] as Map<String, dynamic>?;
    if (d == null || d.isEmpty) {
      final id = seleccion[uid] ?? (await familias()).firstOrNull;
      if (id != null) {
        d = (await db.collection('familias').doc(id).get()).data()?['direccion'];
      }
    }
    d ??= {};
    return DireccionHogar(
      provincia: d['provincia'] ?? '',
      canton: d['canton'] ?? '',
      distrito: d['distrito'] ?? '',
    );
  }

  @override
  Future<ContactoEmergencia> contactoEmergencia() async {
    final d = (await (await _ref()).get()).data()?['contactoEmergencia'] ?? {};
    return ContactoEmergencia(
      nombre: d['nombre'] ?? '',
      telefono: d['telefono'] ?? '',
      relacion: d['relacion'] ?? '',
    );
  }

  @override
  Future<void> guardarDireccion(DireccionHogar d) async {
    await FirebaseFunctions.instance.httpsCallable('guardarDireccionPersonal').call({
      'direccion': {'provincia': d.provincia, 'canton': d.canton, 'distrito': d.distrito},
      'idFamilia': seleccion[uid],
    });
  }
  @override
  Future<void> guardarContactoEmergencia(ContactoEmergencia d) async =>
      (await _ref()).update({
        'contactoEmergencia': {
          'nombre': d.nombre,
          'telefono': d.telefono,
          'relacion': d.relacion,
        },
        'fechaActualizacion': FieldValue.serverTimestamp(),
      });
  Future<void> _miembro(String accion, MiembroFamilia m) async {
    await _operar({
      'accion': accion,
      'familia': (await _ref()).id,
      'id': m.id,
      'nombre': m.nombre,
      'telefono': m.telefono,
      'correo': m.correo,
      'relacion': m.relacion,
    });
  }

  @override
  Future<void> actualizarMiembro(MiembroFamilia m) => _miembro('editar', m);
  @override
  Future<void> agregarMiembro(MiembroFamilia m) =>
      _miembro(m.correo.isEmpty ? 'menor' : 'invitar', m);
}
