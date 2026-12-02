class CategoriaEditor {
  const CategoriaEditor({required this.id, required this.nombre});
  final String id;
  final String nombre;
}

class EditorFormularioArgs {
  const EditorFormularioArgs({this.publicacion, this.solicitudCambio = false});
  final PublicacionEditor? publicacion;
  final bool solicitudCambio;
}

class PublicacionEditor {
  const PublicacionEditor({
    required this.id,
    required this.idAutor,
    required this.autorNombre,
    required this.categoria,
    required this.titulo,
    required this.texto,
    required this.imagenPortada,
    required this.estado,
    required this.esSolicitudCambio,
    required this.fechaActualizacion,
    this.idBoletinOriginal,
    this.motivoRechazo,
  });

  final String id;
  final String idAutor;
  final String autorNombre;
  final String categoria;
  final String titulo;
  final String texto;
  final String imagenPortada;
  final String estado;
  final bool esSolicitudCambio;
  final String? idBoletinOriginal;
  final String? motivoRechazo;
  final DateTime? fechaActualizacion;
}
