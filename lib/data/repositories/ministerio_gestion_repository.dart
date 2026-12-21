import '../models/ministerio_gestion.dart';

abstract interface class MinisterioGestionRepository {
  Future<List<MinisterioGestion>> ministeriosAsignados();
  Future<List<MiembroMinisterio>> miembros(String idMinisterio);
  Future<void> agregarMiembro({
    required String idMinisterio,
    required String nombre,
    required String primerApellido,
    required String tipo,
  });
  Future<void> actualizarEstadoMiembro({
    required String idMinisterio,
    required String idMiembro,
    required String estado,
  });
  Future<List<ReunionMinisterio>> reuniones(String idMinisterio);
  Future<Map<String, AsistenciaMinisterio>> registrosAsistencia({
    required String idMinisterio,
    required String idReunion,
  });
  Future<String> crearReunion({
    required String idMinisterio,
    required String titulo,
    required DateTime fecha,
    required List<AsistenciaMinisterio> asistencia,
  });
  Future<void> guardarAsistencia({
    required String idMinisterio,
    required String idReunion,
    required List<AsistenciaMinisterio> asistencia,
  });
  Future<List<EventoMinisterio>> eventos(String idMinisterio);
  Future<void> crearEvento({
    required String idMinisterio,
    required String titulo,
    required String texto,
    required String lugar,
    required DateTime fecha,
    required String horaInicio,
    required String horaFin,
    bool membresia = false,
  });
  Future<void> cancelarEvento({
    required String idMinisterio,
    required String idEvento,
  });
}
