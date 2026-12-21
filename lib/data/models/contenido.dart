enum TipoNotificacion { evento, anuncio, recordatorio, peticion, ministerio }

class Evento {
  const Evento({
    required this.id,
    required this.titulo,
    required this.inicio,
    required this.fin,
    required this.lugar,
    this.imagenUrl = '',
    this.idMinisterio,
    this.membresia = false,
    this.contadorAsistentes = 0,
    this.texto = '',
  });

  final String id;
  final String titulo;
  final DateTime inicio;
  final DateTime fin;
  final String lugar;
  final String imagenUrl;
  final String? idMinisterio;
  final bool membresia;
  final int contadorAsistentes;
  final String texto;

  bool get esProximo => fin.isAfter(DateTime.now());
}

class Predica {
  const Predica({
    required this.id,
    required this.serie,
    required this.titulo,
    required this.minutos,
    required this.fecha,
    this.imagenUrl = '',
    this.autor = '',
    this.permalink = '',
  });

  final String id;
  final String serie;
  final String titulo;
  final int minutos;
  final DateTime fecha;
  final String imagenUrl;

  final String autor;
  final String permalink;
}

class Ministerio {
  const Ministerio({
    required this.id,
    required this.nombre,
    required this.categoriaId,
    required this.descripcion,
    required this.edades,
    required this.reunion,
    required this.lugar,
    required this.imagenUrl,
    this.logoUrl = '',
    this.eventos = const [],
  });

  final String id;
  final String nombre;
  final String categoriaId;
  final String descripcion;
  final String edades;
  final String reunion;
  final String lugar;
  final String imagenUrl;
  final String logoUrl;
  final List<Evento> eventos;
}

class Publicacion {
  const Publicacion({
    required this.id,
    required this.categoria,
    required this.titulo,
    required this.resumen,
    required this.cuerpo,
    required this.fecha,
    required this.autor,
    this.imagenUrl = '',
    this.autorFotoUrl = '',
    this.imagenAdicional = '',
    this.destacada = false,
    this.meGustas = 0,
    this.comentarios = 0,
  });

  final String id;
  final String categoria;
  final String titulo;
  final String resumen;
  final String cuerpo; // párrafos separados por una línea en blanco
  final DateTime fecha;
  final String autor;
  final String imagenUrl;
  final String autorFotoUrl;
  final String imagenAdicional;
  final bool destacada;
  final int meGustas;
  final int comentarios;
}

class Peticion {
  const Peticion({
    required this.id,
    required this.autor,
    this.idAutor = '',
    this.autorFotoUrl = '',
    required this.anonima,
    required this.texto,
    required this.fecha,
    required this.oraciones,
    required this.comentarios,
    this.titulo = '',
    this._activa = true,
  });

  final String id;
  final String autor;
  final String idAutor;
  final String autorFotoUrl;
  final bool anonima;
  final String texto;
  final DateTime fecha;
  final int oraciones;
  final int comentarios;
  final String titulo;
  static const vigencia = Duration(days: 14);
  final bool _activa;
  bool get activa =>
      _activa && DateTime.now().isBefore(fecha.toUtc().add(vigencia));
}

class Notificacion {
  const Notificacion({
    required this.id,
    this.leida = false,
    required this.tipo,
    required this.titulo,
    required this.subtitulo,
    required this.detalle,
    required this.fecha,
  });

  final String id;
  final bool leida;
  final TipoNotificacion tipo;
  final String titulo;
  final String subtitulo;
  final String detalle;
  final DateTime fecha;
}
