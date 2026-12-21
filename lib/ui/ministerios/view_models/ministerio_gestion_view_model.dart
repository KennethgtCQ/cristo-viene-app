import 'package:flutter/foundation.dart';

import '../../../data/models/ministerio_gestion.dart';
import '../../../data/repositories/ministerio_gestion_repository.dart';

class MinisterioGestionViewModel extends ChangeNotifier {
  MinisterioGestionViewModel(this._repository);

  final MinisterioGestionRepository _repository;
  bool cargando = false;
  bool guardando = false;
  String? error;
  List<MinisterioGestion> ministerios = const [];
  List<MiembroMinisterio> miembros = const [];
  List<ReunionMinisterio> reuniones = const [];
  List<EventoMinisterio> eventos = const [];

  Future<void> cargarMinisterios() => _cargar(() async {
    ministerios = await _repository.ministeriosAsignados();
  });

  Future<void> cargarMiembros(String id) => _cargar(() async {
    miembros = await _repository.miembros(id);
  });

  Future<void> cargarReuniones(String id) => _cargar(() async {
    reuniones = await _repository.reuniones(id);
  });

  Future<void> cargarEventos(String id) => _cargar(() async {
    eventos = await _repository.eventos(id);
  });

  Future<Map<String, AsistenciaMinisterio>> registros({
    required String idMinisterio,
    required String idReunion,
  }) => _repository.registrosAsistencia(
    idMinisterio: idMinisterio,
    idReunion: idReunion,
  );

  Future<void> agregarMiembro({
    required String idMinisterio,
    required String nombre,
    required String apellido,
    required String tipo,
  }) => _guardar(() async {
    await _repository.agregarMiembro(
      idMinisterio: idMinisterio,
      nombre: nombre,
      primerApellido: apellido,
      tipo: tipo,
    );
    miembros = await _repository.miembros(idMinisterio);
  });

  Future<void> actualizarEstado({
    required String idMinisterio,
    required String idMiembro,
    required String estado,
  }) => _guardar(() async {
    await _repository.actualizarEstadoMiembro(
      idMinisterio: idMinisterio,
      idMiembro: idMiembro,
      estado: estado,
    );
    miembros = await _repository.miembros(idMinisterio);
  });

  Future<void> crearReunion({
    required String idMinisterio,
    required String titulo,
    required DateTime fecha,
    required List<AsistenciaMinisterio> asistencia,
  }) => _guardar(() async {
    await _repository.crearReunion(
      idMinisterio: idMinisterio,
      titulo: titulo,
      fecha: fecha,
      asistencia: asistencia,
    );
    reuniones = await _repository.reuniones(idMinisterio);
  });

  Future<void> guardarAsistencia({
    required String idMinisterio,
    required String idReunion,
    required List<AsistenciaMinisterio> asistencia,
  }) => _guardar(
    () => _repository.guardarAsistencia(
      idMinisterio: idMinisterio,
      idReunion: idReunion,
      asistencia: asistencia,
    ),
  );

  Future<void> crearEvento({
    required String idMinisterio,
    required String titulo,
    required String texto,
    required String lugar,
    required DateTime fecha,
    required String horaInicio,
    required String horaFin,
    bool membresia = false,
  }) => _guardar(() async {
    await _repository.crearEvento(
      idMinisterio: idMinisterio,
      titulo: titulo,
      texto: texto,
      lugar: lugar,
      fecha: fecha,
      horaInicio: horaInicio,
      horaFin: horaFin,
      membresia: membresia,
    );
    eventos = await _repository.eventos(idMinisterio);
  });

  Future<void> cancelarEvento({
    required String idMinisterio,
    required String idEvento,
  }) => _guardar(() async {
    await _repository.cancelarEvento(
      idMinisterio: idMinisterio,
      idEvento: idEvento,
    );
    eventos = await _repository.eventos(idMinisterio);
  });

  Future<void> _cargar(Future<void> Function() operation) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (_) {
      error = 'load';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> _guardar(Future<void> Function() operation) async {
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
}
