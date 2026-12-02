import 'package:flutter/foundation.dart';

import '../../../data/models/editor_publicacion.dart';
import '../../../data/repositories/editor_repository.dart';

class EditorViewModel extends ChangeNotifier {
  EditorViewModel(this._repository);
  final EditorRepository _repository;

  bool cargando = false;
  bool guardando = false;
  String? error;
  List<CategoriaEditor> categorias = const [];
  List<PublicacionEditor> publicaciones = const [];

  Future<void> cargarCategorias() async {
    try {
      categorias = await _repository.categorias();
      notifyListeners();
    } catch (_) {
      error = 'load';
      notifyListeners();
    }
  }

  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _repository.categorias(),
        _repository.misPublicaciones(),
      ]);
      categorias = resultados[0] as List<CategoriaEditor>;
      publicaciones = resultados[1] as List<PublicacionEditor>;
    } catch (_) {
      error = 'load';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<String> guardarBorrador({
    String? id,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  }) => _operar(
    () => _repository.guardarBorrador(
      id: id,
      categoria: categoria,
      titulo: titulo,
      texto: texto,
      imagenPortada: imagenPortada,
    ),
  );

  Future<void> enviarARevision(String id) =>
      _operar(() => _repository.enviarARevision(id));

  Future<void> cancelarRevision(String id) =>
      _operar(() => _repository.cancelarRevision(id));

  Future<String> crearSolicitudCambio({
    required String idOriginal,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  }) => _operar(
    () => _repository.crearSolicitudCambio(
      idOriginal: idOriginal,
      categoria: categoria,
      titulo: titulo,
      texto: texto,
      imagenPortada: imagenPortada,
    ),
  );

  Future<T> _operar<T>(Future<T> Function() operation) async {
    guardando = true;
    error = null;
    notifyListeners();
    try {
      return await operation();
    } catch (_) {
      error = 'save';
      rethrow;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }
}
