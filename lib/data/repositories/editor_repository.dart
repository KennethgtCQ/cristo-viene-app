import '../models/editor_publicacion.dart';

abstract interface class EditorRepository {
  Future<List<CategoriaEditor>> categorias();
  Future<List<PublicacionEditor>> misPublicaciones();
  Future<String> guardarBorrador({
    String? id,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  });
  Future<void> enviarARevision(String id);
  Future<void> cancelarRevision(String id);
  Future<String> crearSolicitudCambio({
    required String idOriginal,
    required String categoria,
    required String titulo,
    required String texto,
    required String imagenPortada,
  });
}
