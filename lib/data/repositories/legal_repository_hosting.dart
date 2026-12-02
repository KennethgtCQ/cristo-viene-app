import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../models/documento_legal.dart';
import 'legal_repository.dart';

class LegalRepositoryHosting implements LegalRepository {
  @override
  Future<DocumentoLegal?> obtener(TipoLegal tipo) async {
    final config =
        (await FirebaseFirestore.instance
                .collection('configuracion')
                .doc('legal')
                .get())
            .data();
    final enlace = config?[tipo.name];
    if (enlace == null) return null;
    final uri = Uri.parse(enlace as String);
    if (uri.scheme != 'https') throw const FormatException();
    final r = await http.get(uri).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw StateError('Documento no disponible.');
    final d = jsonDecode(utf8.decode(r.bodyBytes));
    return DocumentoLegal(
      ultimaActualizacion: DateTime.parse(d['ultimaActualizacion']),
      secciones: [
        for (final s in d['secciones'])
          SeccionLegal(titulo: s['titulo'], cuerpo: s['cuerpo']),
      ],
    );
  }
}
