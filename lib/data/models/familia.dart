class MiembroFamilia {
  const MiembroFamilia({
    required this.id,
    required this.nombre,
    required this.relacion,
    this.telefono = '',
    this.correo = '',
    this.fotoUrl = '',
  });

  final String id;
  final String nombre;
  final String relacion;
  final String telefono;
  final String correo;
  final String fotoUrl;
}

class DireccionHogar {
  const DireccionHogar({
    this.provincia = '',
    this.canton = '',
    this.distrito = '',
  });

  final String provincia;
  final String canton;
  final String distrito;
}

class ContactoEmergencia {
  const ContactoEmergencia({
    this.nombre = '',
    this.telefono = '',
    this.relacion = '',
  });

  final String nombre;
  final String telefono;
  final String relacion;
}
