import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushService {
  static bool get disponible =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      Firebase.apps.isNotEmpty;
  static final _subs = <StreamSubscription<dynamic>>[];
  static String? _uid;
  static Future<void> _cola = Future.value();
  static const _token = 'push.token';
  static const _cuenta = 'push.uid';
  static const _fecha = 'push.fecha';

  static void escuchar(void Function(bool abrir) mostrar) {
    if (!disponible) return;
    void recibir(RemoteMessage msg, bool abrir) {
      if (_uid != null &&
          msg.data['uid'] == _uid &&
          msg.data['destino'] == 'notificaciones') {
        mostrar(abrir);
      }
    }

    _subs.add(FirebaseMessaging.onMessage.listen((m) => recibir(m, false)));
    _subs.add(
      FirebaseMessaging.onMessageOpenedApp.listen((m) => recibir(m, true)),
    );
    _subs.add(
      FirebaseMessaging.instance.onTokenRefresh.listen(
        (_) => actualizar(),
        onError: (_) {
          debugPrint('FCM: renovación pendiente');
        },
      ),
    );
  }

  static void detener() {
    _uid = null;
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
  }

  static Future<bool> iniciar(String? uid) async {
    _uid = uid;
    if (!disponible || uid == null) return false;
    actualizar(pedir: true);
    try {
      final m = await FirebaseMessaging.instance.getInitialMessage();
      return _uid == uid &&
          m?.data['uid'] == uid &&
          m?.data['destino'] == 'notificaciones';
    } catch (_) {
      return false;
    }
  }

  static void actualizar({bool pedir = false}) {
    final uid = _uid;
    if (uid == null || !disponible) return;
    _cola = _cola
        .then((_) async {
          if (uid != _uid) return;
          final fcm = FirebaseMessaging.instance;
          final estado = pedir
              ? await fcm.requestPermission()
              : await fcm.getNotificationSettings();
          if (uid != _uid) return;
          if (estado.authorizationStatus == AuthorizationStatus.denied) {
            await _baja();
            return;
          }
          if (estado.authorizationStatus == AuthorizationStatus.notDetermined) {
            return;
          }
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            for (int i = 0; i < 6 && await fcm.getAPNSToken() == null; i++) {
              await Future<void>.delayed(const Duration(seconds: 1));
            }
          }
          final token = await fcm.getToken();
          if (token == null ||
              uid != _uid ||
              FirebaseAuth.instance.currentUser?.uid != uid) {
            return;
          }
          final p = await SharedPreferences.getInstance();
          final anterior = p.getString(_token);
          final ahora = DateTime.now().millisecondsSinceEpoch;
          if (anterior == token &&
              p.getString(_cuenta) == uid &&
              ahora - (p.getInt(_fecha) ?? 0) <
                  const Duration(days: 28).inMilliseconds) {
            return;
          }
          if (uid != _uid) return;
          await _llamar(token, false, anterior);
          await p.setString(_token, token);
          await p.setString(_cuenta, uid);
          await p.setInt(_fecha, ahora);
        })
        .catchError((Object e) {
          debugPrint('FCM: registro pendiente (${e.runtimeType})');
        });
  }

  static Future<void> _llamar(String token, bool baja, String? anterior) async {
    await FirebaseFunctions.instance
        .httpsCallable(
          'dispositivoPush',
          options: HttpsCallableOptions(timeout: const Duration(seconds: 12)),
        )
        .call({'token': token, 'baja': baja, 'anterior': anterior});
  }

  static Future<void> _baja() async {
    final p = await SharedPreferences.getInstance();
    final token = p.getString(_token);
    if (token == null) return;
    await p.remove(_fecha);
    try {
      await _llamar(token, true, null);
      await p.remove(_token);
      await p.remove(_cuenta);
    } catch (_) {
      await FirebaseMessaging.instance.deleteToken();
    }
  }

  static Future<void> salir() async {
    if (!disponible) return;
    _uid = null;
    _cola = _cola.then((_) => _baja()).catchError((Object _) {
      debugPrint('FCM: baja pendiente');
    });
    await _cola.timeout(const Duration(seconds: 4), onTimeout: () {});
  }
}
