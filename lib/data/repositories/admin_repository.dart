import 'dart:typed_data';

import 'contenido_repository.dart' show Pagina;
import '../models/admin_registro.dart';

abstract interface class AdminRepository {
  Future<List<AdminRegistro>> usuarios();
  Future<List<AdminRegistro>> ministerios();
  Future<Map<String, String>> categoriasMinisterios();
  Future<List<AdminRegistro>> publicacionesRevision();
  Future<List<AdminRegistro>> publicacionesPublicadas();
  Future<List<AdminRegistro>> eventos();
  Future<List<AdminRegistro>> iniciativas();
  Future<List<AdminRegistro>> bancos();
  Future<Pagina<AdminRegistro>> paginaOfrendas();
  Future<Pagina<AdminRegistro>> paginaUsuarios();
  Future<Pagina<AdminRegistro>> miembros({
    required String buscar,
    String? evento,
    DateTime? desde,
    DateTime? hasta,
  });
  Future<Pagina<AdminRegistro>> formularios(String uid);
  Future<Pagina<AdminRegistro>> eventosMembresia();
  Future<Uint8List?> fotoMiembro(String ruta);
  Future<List<AdminRegistro>> autorizacionesParentales();
  Future<void> revisarAutorizacionParental(
    AdminRegistro solicitud, {
    required bool aprobar,
    String? metodo,
  });
  Future<int> totalUsuarios();
  Future<void> confirmarOfrenda(String id);
  Future<List<AdminRegistro>> categorias();
  Future<Pagina<AdminRegistro>> paginaLogs();
  Future<void> actualizarUsuario({
    required String uid,
    required String rol,
    required bool activo,
  });
  Future<void> guardarMinisterio({
    String? id,
    required Map<String, dynamic> datos,
    Map<String, Uint8List> imagenes = const {},
  });
  Future<void> desactivarMinisterio(String id);
  Future<void> resolverPublicacion({
    required String id,
    required bool aprobar,
    String motivo = '',
  });
  Future<void> archivarPublicacion(String id);
  Future<void> guardarEvento({
    String? id,
    required Map<String, dynamic> datos,
    Uint8List? portada,
  });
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
