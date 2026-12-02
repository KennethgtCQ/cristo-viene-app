import 'package:flutter/foundation.dart';

import '../../../data/models/admin_registro.dart';
import '../../../data/repositories/admin_repository.dart';

enum AdminSeccion {
  resumen,
  usuarios,
  ministerios,
  publicaciones,
  eventos,
  finanzas,
  categorias,
  auditoria,
  legal,
}

class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._repository);
  final AdminRepository _repository;

  bool cargando = false;
  bool guardando = false;
  String? error;
  List<AdminRegistro> usuarios = const [];
  List<AdminRegistro> ministerios = const [];
  List<AdminRegistro> publicacionesRevision = const [];
  List<AdminRegistro> publicacionesPublicadas = const [];
  List<AdminRegistro> eventos = const [];
  List<AdminRegistro> iniciativas = const [];
  List<AdminRegistro> bancos = const [];
  List<AdminRegistro> ofrendas = const [];
  List<AdminRegistro> categorias = const [];
  List<AdminRegistro> logs = const [];

  Future<void> cargar(AdminSeccion seccion) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      switch (seccion) {
        case AdminSeccion.resumen:
          final resultado = await Future.wait([
            _repository.usuarios(),
            _repository.publicacionesRevision(),
            _repository.eventos(),
          ]);
          usuarios = resultado[0];
          publicacionesRevision = resultado[1];
          eventos = resultado[2];
          break;
        case AdminSeccion.usuarios:
          usuarios = await _repository.usuarios();
          break;
        case AdminSeccion.ministerios:
          ministerios = await _repository.ministerios();
          usuarios = await _repository.usuarios();
          break;
        case AdminSeccion.publicaciones:
          final resultado = await Future.wait([
            _repository.publicacionesRevision(),
            _repository.publicacionesPublicadas(),
          ]);
          publicacionesRevision = resultado[0];
          publicacionesPublicadas = resultado[1];
          break;
        case AdminSeccion.eventos:
          eventos = await _repository.eventos();
          ministerios = await _repository.ministerios();
          break;
        case AdminSeccion.finanzas:
          final resultado = await Future.wait([
            _repository.iniciativas(),
            _repository.bancos(),
            _repository.ofrendas(),
          ]);
          iniciativas = resultado[0];
          bancos = resultado[1];
          ofrendas = resultado[2];
          break;
        case AdminSeccion.categorias:
          categorias = await _repository.categorias();
          break;
        case AdminSeccion.auditoria:
          logs = await _repository.logs();
          break;
        case AdminSeccion.legal:
          break;
      }
    } catch (_) {
      error = 'load';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> operar(Future<void> Function() operation) async {
    guardando = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (_) {
      error = 'save';
      rethrow;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }

  Future<void> actualizarUsuario(String uid, String rol, bool activo) async {
    await operar(
      () => _repository.actualizarUsuario(uid: uid, rol: rol, activo: activo),
    );
    usuarios = await _repository.usuarios();
    notifyListeners();
  }

  Future<void> guardarMinisterio(String? id, Map<String, dynamic> datos) async {
    await operar(() => _repository.guardarMinisterio(id: id, datos: datos));
    ministerios = await _repository.ministerios();
    notifyListeners();
  }

  Future<void> desactivarMinisterio(String id) async {
    await operar(() => _repository.desactivarMinisterio(id));
    ministerios = await _repository.ministerios();
    notifyListeners();
  }

  Future<void> resolverPublicacion(
    String id, {
    required bool aprobar,
    String motivo = '',
  }) async {
    await operar(
      () => _repository.resolverPublicacion(
        id: id,
        aprobar: aprobar,
        motivo: motivo,
      ),
    );
    publicacionesRevision = await _repository.publicacionesRevision();
    publicacionesPublicadas = await _repository.publicacionesPublicadas();
    notifyListeners();
  }

  Future<void> archivarPublicacion(String id) async {
    await operar(() => _repository.archivarPublicacion(id));
    publicacionesPublicadas = await _repository.publicacionesPublicadas();
    notifyListeners();
  }

  Future<void> guardarEvento(String? id, Map<String, dynamic> datos) async {
    await operar(() => _repository.guardarEvento(id: id, datos: datos));
    eventos = await _repository.eventos();
    notifyListeners();
  }

  Future<void> cancelarEvento(String id) async {
    await operar(() => _repository.cancelarEvento(id));
    eventos = await _repository.eventos();
    notifyListeners();
  }

  Future<void> guardarIniciativa(String? id, Map<String, dynamic> datos) async {
    await operar(() => _repository.guardarIniciativa(id: id, datos: datos));
    iniciativas = await _repository.iniciativas();
    notifyListeners();
  }

  Future<void> guardarBanco(String? id, Map<String, dynamic> datos) async {
    await operar(() => _repository.guardarBanco(id: id, datos: datos));
    bancos = await _repository.bancos();
    notifyListeners();
  }

  Future<void> guardarCategoria(String? id, Map<String, dynamic> datos) async {
    await operar(() => _repository.guardarCategoria(id: id, datos: datos));
    categorias = await _repository.categorias();
    notifyListeners();
  }
}
