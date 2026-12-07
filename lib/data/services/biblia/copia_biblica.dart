import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

typedef RegistroBiblico = Map<String, dynamic>;

abstract interface class CopiaBiblica {
  Future<int> revision(String tipo);
  Future<void> guardar(String tipo, Map<String, RegistroBiblico?> lote);
  Stream<Map<String, RegistroBiblico>> paginas(String tipo);
  Future<int> sincronizarPlan(int local);
}

class CopiaBiblicaFirestore implements CopiaBiblica {
  CopiaBiblicaFirestore(String uid)
    : raiz = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection('biblia');
  final CollectionReference<RegistroBiblico> raiz;
  @override
  Future<int> revision(String tipo) async =>
      (await raiz.doc(tipo).get(const GetOptions(source: Source.server)))
              .data()?['revision']
          as int? ??
      0;
  @override
  Future<void> guardar(String tipo, Map<String, RegistroBiblico?> lote) async {
    final meta = raiz.doc(tipo);
    final batch = raiz.firestore.batch();
    for (final entrada in lote.entries) {
      final ref = meta.collection('items').doc(entrada.key);
      final valor = entrada.value;
      if (valor == null) {
        batch.delete(ref);
      } else {
        batch.set(ref, {
          ...valor,
          'fechaActualizacion': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
    batch.set(meta, {
      'revision': FieldValue.increment(1),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Stream<Map<String, RegistroBiblico>> paginas(String tipo) async* {
    final base = raiz
        .doc(tipo)
        .collection('items')
        .orderBy(FieldPath.documentId);
    var consulta = base;
    while (true) {
      final docs =
          (await consulta
                  .limit(100)
                  .get(const GetOptions(source: Source.server)))
              .docs;
      yield {
        for (final doc in docs)
          doc.id: doc.data()
            ..remove('fechaCreacion')
            ..remove('fechaActualizacion'),
      };
      if (docs.length < 100) return;
      consulta = base.startAfterDocument(docs.last);
    }
  }

  @override
  Future<int> sincronizarPlan(int local) async {
    final ref = raiz.doc('planLectura');
    return raiz.firestore.runTransaction((tx) async {
      final anterior =
          (await tx.get(ref)).data()?['diasCompletados'] as int? ?? 0;
      if (local > anterior) {
        tx.set(ref, {
          'planId': 'biblia_por_capitulo',
          'diasCompletados': local,
          'diaActual': min(local + 1, 1189),
          'activo': local < 1189,
          'ultimaLectura': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      return max(local, anterior);
    });
  }
}
