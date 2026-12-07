class MinisterioGestion {
  const MinisterioGestion({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.activo,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final bool activo;
}

class MiembroMinisterio {
  const MiembroMinisterio({
    required this.id,
    required this.nombre,
    required this.primerApellido,
    required this.tipo,
    required this.rol,
    required this.estado,
    this.idUsuario,
    this.fotoUrl,
    this.fechaIngreso,
    this.fechaSolicitud,
  });

  final String id;
  final String nombre;
  final String primerApellido;
  final String tipo;
  final String rol;
  final String estado;
  final String? idUsuario;
  final String? fotoUrl;
  final DateTime? fechaIngreso;
  final DateTime? fechaSolicitud;

  String get nombreCompleto => '$nombre $primerApellido'.trim();
}

class ReunionMinisterio {
  const ReunionMinisterio({
    required this.id,
    required this.titulo,
    required this.fecha,
    required this.totalPresentes,
    required this.totalAusentes,
    this.notas = '',
    this.registroCompleto = true,
  });

  final String id;
  final String titulo;
  final DateTime fecha;
  final int totalPresentes;
  final int totalAusentes;
  final String notas;
  final bool registroCompleto;
}

class AsistenciaMinisterio {
  const AsistenciaMinisterio({
    required this.idMiembro,
    required this.nombre,
    required this.presente,
    this.justificacion = '',
  });

  final String idMiembro;
  final String nombre;
  final bool presente;
  final String justificacion;
}

class EventoMinisterio {
  const EventoMinisterio({
    required this.id,
    required this.titulo,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.lugar,
    required this.activo,
    this.texto = '',
  });

  final String id;
  final String titulo;
  final DateTime fecha;
  final String horaInicio;
  final String horaFin;
  final String lugar;
  final bool activo;
  final String texto;
}
