import '../models/contenido.dart';

abstract class ContenidoRepository {
  Future<List<Evento>> eventos();
  Future<List<Evento>> eventosInicio();
  Future<List<Publicacion>> noticiasInicio({bool actualizar = false});
  Future<Pagina<Evento>> paginaEventos(bool pasados);
  Future<Map<String, String>> categoriasMinisterios();
  Stream<bool> hayAvisosSinLeer();
  Future<Pagina<Notificacion>> paginaAvisos();
  Future<Pagina<Peticion>> paginaPropias();
  Future<Pagina<Publicacion>> paginaBoletin();
  Future<Pagina<Peticion>> paginaOraciones();
  Future<Evento?> evento(String id);
  Future<String?> estadoAsistenciaEvento(String idEvento);
  Future<String> solicitarMembresia(String idEvento, Map<String, dynamic> datos);
  Future<void> cambiarAsistenciaEvento(String idEvento, String estado);
  Future<Pagina<Predica>> predicas(String consulta);
  Future<List<Ministerio>> ministerios();
  Future<Ministerio?> ministerio(String id);
  Future<List<Publicacion>> publicaciones();
  Future<Publicacion?> publicacion(String id);
  Future<List<Peticion>> peticiones();
  Future<List<Peticion>> misPeticiones();
  Future<void> crearPeticion({required String texto, required bool anonima});
  Future<void> leerAviso(String id);
  Future<Map<String, bool>> preferenciasAvisos();
  Future<void> guardarPreferenciaAviso(String clave, bool valor);
  Future<Map<String, dynamic>> estadisticas(String coleccion, String id);
  Future<bool> reaccion(String coleccion, String id);
  Future<void> reaccionar(String coleccion, String id, bool activar);
  Future<Pagina<Comentario>> paginaComentarios(String coleccion, String id);
  Future<Comentario> comentar(
    String coleccion,
    String id,
    String texto, {
    Comentario? respuestaA,
  });
  Future<List<Notificacion>> notificaciones();
}

class Pagina<T> {
  const Pagina(this.items, [this.siguiente]);
  final List<T> items;
  final Future<Pagina<T>> Function()? siguiente;
}

class Comentario {
  const Comentario({
    required this.id,
    required this.texto,
    required this.idAutor,
    required this.autor,
    this.autorFotoUrl = '',
    required this.fecha,
    this.idPadre,
    this.idRaiz,
    this.mencion,
  });
  final String id, texto, idAutor, autor;
  final String autorFotoUrl;
  final DateTime fecha;
  final String? idPadre, idRaiz, mencion;
}
