import '../models/familia.dart';
import 'familia_repository.dart';

/// SOLO DEBUG. Datos basados en el diseño.
class FamiliaRepositoryMock implements FamiliaRepository {
  final _miembros = <MiembroFamilia>[
    const MiembroFamilia(id: 'f1', nombre: 'Esteban Obando', relacion: 'Padre de familia', telefono: '+506 8888 2121'),
    const MiembroFamilia(id: 'f2', nombre: 'Fanny Camacho', relacion: 'La dirección de tu hogar'),
    const MiembroFamilia(id: 'f3', nombre: 'Daniela Obando', relacion: 'Hijo/a', telefono: '+506 8888 1212', correo: 'daniobando@gmail.com'),
    const MiembroFamilia(id: 'f4', nombre: 'Diego Obando', relacion: 'Hijo/a'),
  ];

  DireccionHogar _direccion = const DireccionHogar(provincia: 'Cartago', canton: 'Paraíso', distrito: 'Paraíso');
  ContactoEmergencia _contacto = const ContactoEmergencia(nombre: 'Esteban Obando', telefono: '+506 8888 2121', relacion: 'Padre');

  @override
  Future<List<MiembroFamilia>> miembros() async => List.unmodifiable(_miembros);

  @override
  Future<DireccionHogar> direccion() async => _direccion;

  @override
  Future<ContactoEmergencia> contactoEmergencia() async => _contacto;

  @override
  Future<void> guardarDireccion(DireccionHogar d) async => _direccion = d;

  @override
  Future<void> guardarContactoEmergencia(ContactoEmergencia c) async => _contacto = c;

  @override
  Future<void> actualizarMiembro(MiembroFamilia m) async { _miembros[_miembros.indexWhere((e)=>e.id==m.id)]=m; }
  @override
  Future<void> agregarMiembro(MiembroFamilia m) async => _miembros.add(m);
}
