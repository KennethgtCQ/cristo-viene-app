import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/contenido.dart';
import '../repositories/contenido_repository.dart';
import '../services/auth_service.dart';
import '../services/contenido_service.dart';

/// Fuente Firestore para eventos, ministerios, boletín, prédicas y oraciones.
class ContenidoRepositoryFirebase implements ContenidoRepository {
  ContenidoRepositoryFirebase({
    required ContenidoService contenido,
    required AuthService auth,
  }) : _contenido = contenido,
       _auth = auth;

  final ContenidoService _contenido;
  final AuthService _auth;

  @override
  Future<List<Evento>> eventos() async =>
      (await _contenido.eventos()).map(_evento).toList();

  @override
  Future<List<Predica>> predicas() async {
    final playlists = await _contenido.predicas();
    final resultado = <Predica>[];
    for (final playlist in playlists) {
      final datosPlaylist = playlist.data();
      for (final capitulo in await _contenido.capitulos(playlist.id)) {
        final datos = capitulo.data();
        resultado.add(
          Predica(
            id: capitulo.id,
            serie: _texto(
              datosPlaylist['serie'] ?? datosPlaylist['tituloPlaylist'],
            ),
            titulo: _texto(datos['titulo']),
            minutos: (_numero(datos['duracionMs']) / 60000).round(),
            fecha: _fecha(
              datosPlaylist['fecha'] ?? datosPlaylist['ultimaSincronizacion'],
            ),
            imagenUrl: _texto(
              datos['portadaUrl'] ?? datosPlaylist['portadaPlaylistUrl'],
            ),
          ),
        );
      }
    }
    return resultado;
  }

  @override
  Future<List<Ministerio>> ministerios() async {
    final docs = await _contenido.ministerios();
    final eventos = await this.eventos();
    return docs.map((doc) => _ministerio(doc, eventos)).toList();
  }

  @override
  Future<Ministerio?> ministerio(String id) async {
    final doc = await _contenido.ministerio(id);
    final datos = doc.data();
    if (!doc.exists ||
        datos == null ||
        datos['activo'] != true ||
        datos['publico'] != true) {
      return null;
    }
    final eventos = (await this.eventos())
        .where((evento) => evento.idMinisterio == id)
        .toList();
    return _ministerio(doc, eventos);
  }

  @override
  Future<List<Publicacion>> publicaciones() async =>
      (await _contenido.publicaciones()).map(_publicacion).toList();

  @override
  Future<Publicacion?> publicacion(String id) async {
    final doc = await _contenido.publicacion(id);
    final datos = doc.data();
    if (!doc.exists || datos == null || datos['estado'] != 'publicada')
      return null;
    return _publicacion(doc);
  }

  @override
  Future<List<Peticion>> peticiones() async =>
      (await _contenido.peticiones()).map(_peticion).toList();

  @override
  Future<List<Peticion>> misPeticiones() async {
    final uid = _auth.uidActual;
    if (uid == null) return const [];
    return (await _contenido.misPeticiones(uid)).map(_peticion).toList();
  }

  @override
  Future<void> crearPeticion({
    required String texto,
    required bool anonima,
  }) async {
    final uid = _auth.uidActual;
    if (uid == null)
      throw StateError('Inicia sesión para enviar una petición.');
    final perfil =
        await _contenido.obtenerPerfil(uid) ?? const <String, dynamic>{};
    await _contenido.crearPeticion({
      'idAutor': uid,
      'autorNombre': anonima
          ? ''
          : '${_texto(perfil['nombre'])} ${_texto(perfil['primerApellido'])}'
                .trim(),
      'autorFotoUrl': anonima ? '' : _texto(perfil['fotoUrl']),
      'titulo': texto.trim().split('\n').first,
      'texto': texto.trim(),
      'idTipo': 'oracion',
      'esAnonima': anonima,
      'visibilidad': 'publica',
      'contadorComentarios': 0,
      'contadorOraciones': 0,
      'fechaCreacion': FieldValue.serverTimestamp(),
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<Notificacion>> notificaciones() async {
    final uid = _auth.uidActual;
    if (uid == null) return const [];
    return (await _contenido.notificaciones(uid)).map(_notificacion).toList();
  }

  Evento _evento(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final fecha = _fecha(data['fecha']);
    return Evento(
      id: doc.id,
      idMinisterio: data['idMinisterio'] as String?,
      titulo: _texto(data['titulo']),
      inicio: _conHora(fecha, data['horaInicio']),
      fin: _conHora(fecha, data['horaFin']),
      lugar: _texto(data['lugar']),
      imagenUrl: _texto(data['imagenPortada']),
    );
  }

  Ministerio _ministerio(
    DocumentSnapshot<Map<String, dynamic>> doc,
    List<Evento> eventos,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final edades = data['rangoEdad'];
    return Ministerio(
      id: doc.id,
      nombre: _texto(data['nombre']),
      categoriaId: _texto(data['idCategoria']),
      descripcion: _texto(data['descripcion']),
      edades: edades is Map
          ? '${_texto(edades['edadMinima'])} - ${_texto(edades['edadMaxima'])}'
          : '',
      reunion: _texto(data['horario']),
      lugar: _texto(data['lugar']),
      imagenUrl: _texto(data['imagenFondo'] ?? data['logo']),
      eventos: eventos
          .where((evento) => evento.idMinisterio == doc.id)
          .toList(),
    );
  }

  Publicacion _publicacion(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Publicacion(
      id: doc.id,
      categoria: _texto(data['idCategoria']),
      titulo: _texto(data['titulo']),
      resumen: _resumen(_texto(data['texto'])),
      cuerpo: _texto(data['texto']),
      fecha: _fecha(data['fechaPublicacion'] ?? data['fechaCreacion']),
      autor: _texto(data['autorNombre']),
      imagenUrl: _texto(data['imagenPortada']),
      destacada: data['destacada'] == true,
      meGustas: _numero(data['contadorLikes']),
      comentarios: _numero(data['contadorComentarios']),
    );
  }

  Peticion _peticion(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final anonima = data['esAnonima'] == true;
    return Peticion(
      id: doc.id,
      autor: anonima ? '' : _texto(data['autorNombre']),
      anonima: anonima,
      texto: _texto(data['texto']),
      fecha: _fecha(data['fechaCreacion']),
      oraciones: _numero(data['contadorOraciones']),
      comentarios: _numero(data['contadorComentarios']),
      titulo: _texto(data['titulo']),
    );
  }

  Notificacion _notificacion(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final tipo = switch (_texto(data['tipo'])) {
      'evento' => TipoNotificacion.evento,
      'anuncio' || 'boletin' => TipoNotificacion.anuncio,
      'recordatorio' => TipoNotificacion.recordatorio,
      'ministerio' => TipoNotificacion.ministerio,
      _ => TipoNotificacion.peticion,
    };
    final meta = data['meta'];
    return Notificacion(
      id: doc.id,
      tipo: tipo,
      titulo: _texto(data['titulo']),
      subtitulo: _texto(data['subtitulo'] ?? data['grupo']),
      detalle: _texto(
        data['detalle'] ?? (meta is Map ? meta['detalle'] : null),
      ),
      fecha: _fecha(data['fechaActualizacion'] ?? data['fechaCreacion']),
    );
  }

  String _resumen(String texto) =>
      texto.length <= 150 ? texto : '${texto.substring(0, 147)}…';

  String _texto(Object? valor) => valor?.toString() ?? '';

  int _numero(Object? valor) => valor is num ? valor.toInt() : 0;

  DateTime _fecha(Object? valor) {
    if (valor is Timestamp) return valor.toDate();
    if (valor is DateTime) return valor;
    if (valor is String) return DateTime.tryParse(valor) ?? DateTime.now();
    return DateTime.now();
  }

  DateTime _conHora(DateTime fecha, Object? horaValor) {
    final hora = _texto(horaValor).split(':');
    if (hora.length < 2) return fecha;
    final h = int.tryParse(hora[0]) ?? 0;
    final m = int.tryParse(hora[1]) ?? 0;
    return DateTime(fecha.year, fecha.month, fecha.day, h, m);
  }
}
