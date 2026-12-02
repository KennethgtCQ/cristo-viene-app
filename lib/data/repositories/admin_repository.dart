import '../models/admin_registro.dart';

abstract interface class AdminRepository {
  Future<List<AdminRegistro>> usuarios();
  Future<List<AdminRegistro>> ministerios();
  Future<List<AdminRegistro>> publicacionesRevision();
  Future<List<AdminRegistro>> publicacionesPublicadas();
  Future<List<AdminRegistro>> eventos();
  Future<List<AdminRegistro>> iniciativas();
  Future<List<AdminRegistro>> bancos();
  Future<List<AdminRegistro>> ofrendas();
  Future<List<AdminRegistro>> categorias();
  Future<List<AdminRegistro>> logs();
  Future<void> actualizarUsuario({
    required String uid,
    required String rol,
    required bool activo,
  });
  Future<void> guardarMinisterio({
    String? id,
    required Map<String, dynamic> datos,
  });
  Future<void> desactivarMinisterio(String id);
  Future<void> resolverPublicacion({
    required String id,
    required bool aprobar,
    String motivo = '',
  });
  Future<void> archivarPublicacion(String id);
  Future<void> guardarEvento({String? id, required Map<String, dynamic> datos});
  Future<void> cancelarEvento(String id);
  Future<void> guardarIniciativa({
    String? id,
    required Map<String, dynamic> datos,
  });
  Future<void> guardarBanco({String? id, required Map<String, dynamic> datos});
  Future<void> guardarCategoria({
    String? id,
    required Map<String, dynamic> datos,
  });
}
