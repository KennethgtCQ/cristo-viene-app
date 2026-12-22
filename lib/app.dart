import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/single_child_widget.dart';
import 'config/routes.dart';
import 'data/services/push_service.dart';
import 'data/services/audio_predicas.dart';
import 'core/theme/app_theme.dart';
import 'data/models/preferencias_locales.dart';
import 'l10n/app_localizations.dart';
import 'ui/auth/view_models/auth_view_model.dart';
import 'ui/perfil/view_models/preferencias_view_model.dart';

ThemeMode temaDeApp(ModoTema tema) => switch (tema) {
  ModoTema.claro => ThemeMode.light,
  ModoTema.oscuro => ThemeMode.dark,
  ModoTema.sistema => ThemeMode.system,
};

class CristoVieneApp extends StatelessWidget {
  const CristoVieneApp({super.key, required this.dependencias});

  final List<SingleChildWidget> dependencias;

  @override
  Widget build(BuildContext context) =>
      MultiProvider(providers: dependencias, child: const _AppRaiz());
}

/// Vive debajo de los providers porque el router necesita el AuthViewModel.
class _AppRaiz extends StatefulWidget {
  const _AppRaiz();

  @override
  State<_AppRaiz> createState() => _AppRaizState();
}

class _AppRaizState extends State<_AppRaiz> {
  late final GoRouter _router = crearRouter(context.read<AuthViewModel>());
  final _mensajes = GlobalKey<ScaffoldMessengerState>();
  late final AuthViewModel _auth = context.read<AuthViewModel>();
  late final AppLifecycleListener _ciclo;
  String? _cuenta;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: () => PushService.actualizar());
    PushService.escuchar(_aviso);
    _auth.addListener(_sesion);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sesion();
    });
  }

  Future<void> _sesion() async {
    final u = _auth.usuario;
    final uid = u != null && u.activo && !u.registroPendiente && u.perfilCompleto
        ? u.idUsuario : null;
    if (_cuenta == uid) return;
    if (_cuenta != null) SesionPredica.actual?.cerrar();
    _cuenta = uid;
    if (await PushService.iniciar(uid) && mounted) _aviso(true);
  }

  void _aviso(bool abrir) {
    final uid = _cuenta;
    void ver() {
      if (mounted && uid != null && _cuenta == uid &&
          _router.routeInformationProvider.value.uri.path != '/notificaciones') {
        _router.push('/notificaciones');
      }
    }
    if (abrir) return ver();
    final en = _mensajes.currentContext == null ? false :
        Localizations.maybeLocaleOf(_mensajes.currentContext!)?.languageCode == 'en';
    _mensajes.currentState?.showSnackBar(SnackBar(
      content: Text(en ? 'New notification' : 'Nueva notificación'),
      action: SnackBarAction(label: en ? 'View' : 'Ver', onPressed: ver),
    ));
  }

  @override
  void dispose() {
    _auth.removeListener(_sesion);
    _ciclo.dispose();
    PushService.detener();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PreferenciasViewModel>(
        builder: (context, vm, _) {
          final p = vm.preferencias;
          final acento = p.colorAcento == null ? null : Color(p.colorAcento!);

          return MaterialApp.router(
            scaffoldMessengerKey: _mensajes,
            title: 'CristoViene',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            theme: AppTheme.claro(acento),
            darkTheme: AppTheme.oscuro(acento),
            themeMode: temaDeApp(p.tema),
            locale: Locale(p.idioma),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // El tamaño de texto elegido se suma al del sistema.
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  MediaQuery.textScalerOf(context).scale(1) * p.tamanoTexto.factor,
                ),
              ),
              child: child!,
            ),
          );
        },
    );
  }
}
