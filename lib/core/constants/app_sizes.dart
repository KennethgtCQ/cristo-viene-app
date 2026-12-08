import 'package:flutter/foundation.dart';

/// Medidas en dp. El diseño base de Figma es de 393 x 852.
abstract final class AppSizes {
  static bool get androidNativo =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static double get margenSuperiorBarra => androidNativo ? 8.0 : 0.0;
  static const margenBarra = 16.0;
  static const radio = 15.0;
  static const radioPildora = 50.0;
  static const alturaControl = 50.0;
  static const alturaTab = 34.0;
  static const alturaBarraNav = 57.0;
  static const iconoNav = 30.0;
  static const paddingPantalla = 24.0;
  static const paddingAuth = 37.0;
}
