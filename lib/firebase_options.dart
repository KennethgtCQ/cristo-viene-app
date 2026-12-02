import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// ConfiguraciÃ³n cliente de Firebase. Las opciones web se reciben al compilar
/// desde --dart-define; las opciones mÃ³viles corresponden a los archivos
/// google-services.json y GoogleService-Info.plist del proyecto.
class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (kIsWeb) return _web;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError(
        'Firebase no estÃ¡ configurado para esta plataforma.',
      ),
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBOcMc2sFow8zmqK55Rsn_UQTbfMaU1egg',
    appId: '1:683950291021:android:aac74749c11413361e8404',
    messagingSenderId: '683950291021',
    projectId: 'cv-app-67cf4',
    storageBucket: 'cv-app-67cf4.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDL7v0jTLUue8wl1LDS661tc-muz3EN7zY',
    appId: '1:683950291021:ios:330118991096e2061e8404',
    messagingSenderId: '683950291021',
    projectId: 'cv-app-67cf4',
    storageBucket: 'cv-app-67cf4.firebasestorage.app',
    iosBundleId: 'com.cristoviene.app',
  );

  static FirebaseOptions? get _web {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBZB0-RqhVoFyifbUUTG1kVAgbdq6Q_rPE',
      appId: '1:683950291021:web:7a4c4e91bf651bec1e8404',
      authDomain: 'cv-app-67cf4.firebaseapp.com',
      messagingSenderId: '683950291021',
      projectId: 'cv-app-67cf4',
      storageBucket: 'cv-app-67cf4.firebasestorage.app',
    );
  }
}
