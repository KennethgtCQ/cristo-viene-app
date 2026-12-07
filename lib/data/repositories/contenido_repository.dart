import '../models/contenido.dart';

abstract class ContenidoRepository {
  Future<List<Evento>> eventos();
  Future<List<Evento>> eventosInicio();
  Future<List<Publicacion>> noticiasInicio();
  Future<Pagina<Evento>> paginaEventos(bool pasados);
  Future<Pagina<Ministerio>> paginaMinisterios();
  Future<Pagina<Notificacion>> paginaAvisos();
  Future<Pagina<Peticion>> paginaPropias();
  Future<Pagina<Publicacion>> paginaBoletin();
  Future<Pagina<Peticion>> paginaOraciones();
  Future<Evento?> evento(String id);
  Future<String?> estadoAsistenciaEvento(String idEvento);
  Future<void> cambiarAsistenciaEvento(String idEvento, String estado);
  Future<List<Predica>> predicas();
  Future<List<Predica>?> predicasGuardadas();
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
  Future<String> comentar(String coleccion, String id, String texto);
  Future<List<Notificacion>> notificaciones();
}

class Pagina<T> {
  const Pagina(this.items, [this.siguiente]);
  final List<T> items;
  final Future<Pagina<T>> Function()? siguiente;
}

typedef Comentario = ({String id, String texto});
