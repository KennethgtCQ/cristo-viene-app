import 'dart:convert';

import 'package:flutter/services.dart';

import 'familia.dart';

class CatalogoMembresia {
  CatalogoMembresia._(Map<String, dynamic> datos)
    : zonas = (datos['ubicaciones'] as Map<String, dynamic>).map(
        (p, cantones) => MapEntry(
          p,
          (cantones as Map<String, dynamic>).map(
            (c, d) => MapEntry(c, List<String>.from(d)),
          ),
        ),
      ),
      civil = List<String>.from(datos['civil']),
      grupos = List<String>.from(datos['grupos']),
      ministerios = List<String>.from(datos['ministerios']);

  static CatalogoMembresia? _cache;

  static Future<CatalogoMembresia> get local async {
    return _cache ??= CatalogoMembresia._(
      jsonDecode(await rootBundle.loadString('assets/data/membresia.json')),
    );
  }

  final Map<String, Map<String, List<String>>> zonas;
  final List<String> civil, grupos, ministerios;

  static String normalizar(String s) {
    var valor = s.toLowerCase().trim();
    const letras = 'áéíóúü';
    for (var i = 0; i < letras.length; i++) {
      valor = valor.replaceAll(letras[i], 'aeiouu'[i]);
    }
    return valor.replaceAll(RegExp(r'\s+'), ' ');
  }

  // Admite direcciones anteriores escritas a mano sin mezclar cantones homónimos.
  DireccionHogar resolver(DireccionHogar d) {
    String buscar(Iterable<String> lista, String s) =>
        lista.where((v) => normalizar(v) == normalizar(s)).firstOrNull ?? '';
    final provincia = buscar(zonas.keys, d.provincia);
    final cantones = zonas[provincia];
    var canton = buscar(cantones?.keys ?? [], d.canton);
    if (canton.isEmpty &&
        normalizar(d.canton) == normalizar(provincia) &&
        cantones?.containsKey('Central') == true) {
      canton = 'Central';
    }
    final distrito = buscar(cantones?[canton] ?? [], d.distrito);
    return DireccionHogar(
      provincia: provincia,
      canton: canton,
      distrito: distrito,
    );
  }
}
