import '../models/familia.dart';

abstract class FamiliaRepository {
  Future<List<MiembroFamilia>> miembros();
  Future<DireccionHogar> direccion();
  Future<ContactoEmergencia> contactoEmergencia();
  Future<void> guardarDireccion(DireccionHogar direccion);
  Future<void> guardarContactoEmergencia(ContactoEmergencia contacto);
  Future<void> actualizarMiembro(MiembroFamilia miembro);
  Future<void> agregarMiembro(MiembroFamilia miembro);
}
