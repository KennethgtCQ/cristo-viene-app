import 'package:cv_app/core/errors/error_auth.dart';
import 'package:cv_app/data/models/usuario.dart';
import 'package:cv_app/data/repositories/auth_repository_mock.dart';
import 'package:cv_app/ui/auth/view_models/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Sesion extends AuthRepositoryMock {
  ErrorAuth? fallo = ErrorAuth.sinConexion;
  @override
  Stream<Usuario?> get estadoUsuario async* {
    final error = fallo;
    if (error != null) throw AuthException(error);
    yield const Usuario(
      idUsuario: 'ana',
      nombre: 'Ana',
      primerApellido: 'Ruiz',
      idRol: 'usuario',
      correoElectronico: 'ana@example.test',
    );
  }
}

void main() {
  test(
    'Un error temporal de perfil permite reintentar sin cerrar la sesión',
    () async {
      final sesion = _Sesion();
      final vm = AuthViewModel(sesion);
      await Future<void>.delayed(Duration.zero);
      expect(vm.perfilNoDisponible, isTrue);
      sesion.fallo = null;
      await vm.reintentarSesion();
      await Future<void>.delayed(Duration.zero);
      expect(vm.perfilNoDisponible, isFalse);
      expect(vm.usuario?.idUsuario, 'ana');
      vm.dispose();
    },
  );
  test('Una cuenta inactiva pierde acceso a los módulos privados', () async {
    final vm = AuthViewModel(_Sesion()..fallo = ErrorAuth.noDisponible);
    await Future<void>.delayed(Duration.zero);
    expect(vm.perfilNoDisponible, isFalse);
    expect(vm.usuario, isNull);
    vm.dispose();
  });
}
