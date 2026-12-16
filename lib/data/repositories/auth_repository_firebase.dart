import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:intl/intl.dart';

import '../../core/errors/error_auth.dart';
import '../models/datos_perfil.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../services/otp_service.dart';
import '../services/usuario_service.dart';
import 'auth_repository.dart';

/// Implementación Firebase del contrato de autenticación y perfil.
class AuthRepositoryFirebase implements AuthRepository {
  AuthRepositoryFirebase({
    required this._auth,
    required this._otp,
    required this._usuarios,
  });

  final AuthService _auth;
  final OtpService _otp;
  final UsuarioService _usuarios;

  @override
  Stream<Usuario?> get estadoUsuario => _auth.estadoAuth
      .asyncMap((user) async {
        if (user == null) return null;
        return _perfilDeSesion(user);
      })
      .handleError((Object error) {
        throw _mapearError(error);
      });

  @override
  Future<Usuario> login(String correo, String contrasena) async {
    try {
      final credencial = await _auth.ingresar(correo, contrasena);
      final usuario = credencial.user;
      if (usuario == null) {
        throw const AuthException(ErrorAuth.credencialesInvalidas);
      }
      final perfil = await _perfilDeSesion(usuario);
      return perfil;
    } catch (error) {
      throw _mapearError(error);
    }
  }

  final _perfilesPendientes = <String, Future<Usuario>>{};

  Future<Usuario> _perfilDeSesion(User user) => _perfilesPendientes.putIfAbsent(
    user.uid,
    () => _cargarPerfil(user).whenComplete(() {
      _perfilesPendientes.remove(user.uid);
    }),
  );

  Future<Usuario> _cargarPerfil(User user) async {
    final social = user.providerData.any(
      (p) => p.providerId == 'google.com' || p.providerId == 'apple.com',
    );
    final puedeReparar = social || user.emailVerified;
    Usuario? perfil;
    try {
      perfil = await _usuarios.obtener(user.uid);
    } on FirebaseException catch (error) {
      // Los perfiles suspendidos siguen sin acceso. Un registro pendiente
      // solo puede consultar su propio documento para ver su estado.
      if (error.code != 'permission-denied') rethrow;
      if (!puedeReparar) {
        await _auth.cerrarSesion();
        throw const AuthException(ErrorAuth.noDisponible);
      }
    }
    if (perfil == null && puedeReparar) {
      final proveedor = (await user.getIdTokenResult()).signInProvider;
      if (proveedor != 'google.com' &&
          proveedor != 'apple.com' &&
          !(proveedor == 'password' && user.emailVerified)) {
        throw const AuthException(ErrorAuth.noDisponible);
      }
      try {
        await FirebaseFunctions.instanceFor(region: 'us-central1')
            .httpsCallable('asegurarPerfilSocial')
            .call();
        perfil = await _usuarios.obtener(user.uid);
      } on FirebaseException catch (error) {
        if (error.code != 'permission-denied') rethrow;
        await _auth.cerrarSesion();
        throw const AuthException(ErrorAuth.noDisponible);
      }
    }
    if (perfil == null) throw const AuthException(ErrorAuth.registroFallido);
    if (!perfil.activo && !perfil.registroPendiente) {
      await _auth.cerrarSesion();
      throw const AuthException(ErrorAuth.noDisponible);
    }
    return perfil;
  }

  @override
  Future<Usuario> loginConProveedor(ProveedorAuth proveedor) async {
    try {
      final oauth = switch (proveedor) {
        ProveedorAuth.google => GoogleAuthProvider(),
        ProveedorAuth.apple => AppleAuthProvider()..addScope('email'),
      };
      final user = (await _auth.ingresarConProveedor(oauth)).user;
      if (user == null) throw const AuthException(ErrorAuth.registroFallido);
      return await _perfilDeSesion(user);
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<void> logout() => _auth.cerrarSesion();

  @override
  Future<String> solicitarOtp(String tipo, String correo) async {
    try {
      final respuesta = await _otp.solicitar(tipo, correo);
      final id = respuesta['idOtp'];
      if (id is! String || id.isEmpty) {
        throw const AuthException(ErrorAuth.desconocido);
      }
      return id;
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<void> verificarOtp(String idOtp, String codigo) async {
    try {
      await _otp.verificar(idOtp, codigo);
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<Usuario> registrarConOtp({
    required String idOtp,
    required String codigo,
    required String correo,
    required String contrasena,
  }) async {
    try {
      await _otp.registrar(
        idOtp: idOtp,
        codigo: codigo,
        correo: correo,
        contrasena: contrasena,
      );
      final credencial = await _auth.ingresar(correo, contrasena);
      final uid = credencial.user?.uid;
      if (uid == null) throw const AuthException(ErrorAuth.registroFallido);
      final perfil = await _usuarios.obtener(uid);
      if (perfil == null) throw const AuthException(ErrorAuth.registroFallido);
      return perfil;
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<void> cambiarContrasenaConOtp({
    required String idOtp,
    required String codigo,
    required String correo,
    required String nuevaContrasena,
  }) async {
    try {
      await _otp.cambiarContrasena(
        idOtp: idOtp,
        codigo: codigo,
        correo: correo,
        nuevaContrasena: nuevaContrasena,
      );
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<Usuario> completarPerfil(DatosPerfil datos) async {
    final perfil = await consultarRegistro();
    if (perfil.fechaNacimiento == null) {
      await actualizarFechaNacimiento(datos.fechaNacimiento);
    }
    return _actualizar({
      'nombre': datos.nombre.trim(),
      'primerApellido': datos.primerApellido.trim(),
      'segundoApellido': datos.segundoApellido.trim(),
      'genero': datos.genero.id,
    });
  }

  @override
  Future<Usuario> registrarEdad(DateTime fecha) =>
      _operarRegistro('registrarEdad', {'fecha': _fechaCivil(fecha)});

  @override
  Future<Usuario> enviarAutorizacionParental(String correo) =>
      _operarRegistro('enviarAutorizacionParental', {'correo': correo});

  @override
  Future<Usuario> consultarRegistro() async {
    final uid = _auth.uidActual;
    if (uid == null) throw const AuthException(ErrorAuth.credencialesInvalidas);
    try {
      final perfil = await _usuarios.obtener(uid);
      if (perfil == null) throw const AuthException(ErrorAuth.registroFallido);
      return perfil;
    } catch (error) {
      throw _mapearError(error);
    }
  }

  String _fechaCivil(DateTime fecha) => DateFormat('yyyy-MM-dd', 'en').format(fecha);

  Future<Usuario> _operarRegistro(String funcion, Map<String, String> datos) async {
    try {
      await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable(funcion)
          .call(datos);
      return await consultarRegistro();
    } catch (error) {
      throw _mapearError(error);
    }
  }

  @override
  Future<Usuario> actualizarNombre(String nombre, String primerApellido, String segundoApellido) =>
      _actualizar({
        'nombre': nombre.trim(),
        'primerApellido': primerApellido.trim(),
        'segundoApellido': segundoApellido.trim(),
      });

  @override
  Future<Usuario> actualizarTelefono(String telefono) =>
      _actualizar({'telefono': telefono.trim()});

  @override
  Future<Usuario> actualizarGenero(String genero) =>
      _actualizar({'genero': genero});

  @override
  Future<Usuario> actualizarFechaNacimiento(DateTime fecha) =>
      _operarRegistro('actualizarNacimiento', {'fecha': _fechaCivil(fecha)});

  Future<Usuario> _actualizar(Map<String, dynamic> cambios) async {
    final uid = _auth.uidActual;
    if (uid == null) throw const AuthException(ErrorAuth.credencialesInvalidas);
    try {
      return await _usuarios.actualizar(uid, cambios);
    } catch (error) {
      throw _mapearError(error);
    }
  }

  AuthException _mapearError(Object error) {
    if (error is AuthException) return error;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          const AuthException(ErrorAuth.credencialesInvalidas),
        'network-request-failed' => const AuthException(ErrorAuth.sinConexion),
        'too-many-requests' => const AuthException(
          ErrorAuth.demasiadosIntentos,
        ),
        'email-already-in-use' => const AuthException(
          ErrorAuth.registroFallido,
        ),
        _ => const AuthException(ErrorAuth.desconocido),
      };
    }
    if (error is FirebaseFunctionsException) {
      switch (error.details) {
        case 'edad-minima':
          return const AuthException(ErrorAuth.edadMinima);
        case 'correo-responsable':
          return const AuthException(ErrorAuth.correoResponsable);
        case 'revision-fecha':
          return const AuthException(ErrorAuth.revisionFecha);
      }
      return switch (error.code) {
        'invalid-argument' ||
        'unauthenticated' => const AuthException(ErrorAuth.codigoInvalido),
        'deadline-exceeded' => const AuthException(ErrorAuth.codigoExpirado),
        'resource-exhausted' => const AuthException(
          ErrorAuth.demasiadosIntentos,
        ),
        'unavailable' => const AuthException(ErrorAuth.sinConexion),
        'already-exists' ||
        'failed-precondition' => const AuthException(ErrorAuth.registroFallido),
        _ => const AuthException(ErrorAuth.desconocido),
      };
    }
    return const AuthException(ErrorAuth.desconocido);
  }
}
