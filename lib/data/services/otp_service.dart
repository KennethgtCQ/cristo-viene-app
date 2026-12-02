import 'package:cloud_functions/cloud_functions.dart';

/// Cliente de las Cloud Functions que gestionan OTP y credenciales.
class OtpService {
  OtpService(this._functions);

  final FirebaseFunctions _functions;

  Future<Map<String, dynamic>> solicitar(String tipo, String destino) async {
    final resultado = await _functions.httpsCallable('solicitarOtp').call({
      'tipo': tipo,
      'destino': destino,
      'destinoTipo': 'correo',
    });
    return _mapa(resultado.data);
  }

  Future<void> verificar(String idOtp, String codigo) async {
    await _functions.httpsCallable('verificarOtp').call({
      'idOtp': idOtp,
      'codigo': codigo,
    });
  }

  Future<Map<String, dynamic>> registrar({
    required String idOtp,
    required String codigo,
    required String correo,
    required String contrasena,
  }) async {
    final resultado = await _functions.httpsCallable('registrarConOtp').call({
      'idOtp': idOtp,
      'codigo': codigo,
      'correo': correo,
      'contrasena': contrasena,
    });
    return _mapa(resultado.data);
  }

  Future<void> cambiarContrasena({
    required String idOtp,
    required String codigo,
    required String correo,
    required String nuevaContrasena,
  }) async {
    await _functions.httpsCallable('cambiarContrasenaConOtp').call({
      'idOtp': idOtp,
      'codigo': codigo,
      'correo': correo,
      'nuevaContrasena': nuevaContrasena,
    });
  }

  Map<String, dynamic> _mapa(Object? data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const FormatException(
      'La Cloud Function devolvió una respuesta inválida.',
    );
  }
}
