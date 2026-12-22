import '../core/widgets/app_bottom_nav.dart';
import '../ui/predicas/widgets/mini_reproductor.dart';
import '../core/constants/app_icons.dart';
import '../l10n/app_localizations.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/widgets/app_shell.dart';
import '../core/widgets/campana_notificaciones.dart';
import '../data/models/documento_legal.dart';
import '../data/models/ministerio_gestion.dart';
import '../data/models/editor_publicacion.dart';
import '../data/repositories/legal_repository.dart';
import '../data/repositories/ministerio_gestion_repository.dart';
import '../data/repositories/editor_repository.dart';
import '../ui/auth/view_models/auth_view_model.dart';
import '../ui/auth/views/acceso_denegado_screen.dart';
import '../ui/auth/views/autorizacion_parental_screen.dart';
import '../ui/auth/views/bienvenida_screen.dart';
import '../ui/auth/views/cambiar_contrasena_screen.dart';
import '../ui/auth/views/completar_perfil_screen.dart';
import '../ui/auth/views/login_screen.dart';
import '../ui/auth/views/otp_screen.dart';
import '../ui/auth/views/recuperar_contrasena_screen.dart';
import '../ui/auth/views/registro_screen.dart';
import '../ui/auth/views/splash_screen.dart';
import '../ui/biblia/views/biblia_screen.dart';
import '../ui/boletin/views/boletin_screen.dart';
import '../ui/boletin/views/publicacion_detalle_screen.dart';
import '../ui/dev/views/galeria_componentes_screen.dart';
import '../ui/eventos/views/eventos_screen.dart';
import '../ui/eventos/views/evento_detalle_screen.dart';
import '../ui/inicio/views/inicio_screen.dart';
import '../ui/legal/view_models/legal_view_model.dart';
import '../ui/legal/views/legal_screen.dart';
import '../ui/ministerios/views/ministerio_detalle_screen.dart';
import '../ui/ministerios/views/ministerios_screen.dart';
import '../ui/ministerios/views/panel_lider_screen.dart';
import '../ui/ministerios/views/gestion_ministerio_screen.dart';
import '../ui/ministerios/view_models/ministerio_gestion_view_model.dart';
import '../ui/boletin/view_models/editor_view_model.dart';
import '../ui/boletin/views/editor_publicaciones_screen.dart';
import '../ui/boletin/views/editor_publicacion_form_screen.dart';
import '../ui/admin/views/admin_panel_screen.dart';
import '../ui/notificaciones/views/notificaciones_screen.dart';
import '../ui/ofrendas/views/ofrendas_screen.dart';
import '../ui/oraciones/views/mis_peticiones_screen.dart';
import '../ui/oraciones/views/oraciones_screen.dart';
import '../ui/predicas/views/predicas_screen.dart';
import '../ui/configuracion/views/apariencia_screen.dart';
import '../ui/configuracion/views/configuracion_screen.dart';
import '../ui/configuracion/views/contacto_emergencia_screen.dart';
import '../ui/configuracion/views/direccion_screen.dart';
import '../ui/configuracion/views/familia_screen.dart';
import '../ui/configuracion/views/idioma_screen.dart';
import '../ui/configuracion/views/miembros_familia_screen.dart';
import '../ui/configuracion/views/notificaciones_config_screen.dart';
import '../ui/configuracion/views/seguridad_screen.dart';
import '../ui/perfil/views/cambiar_fecha_nacimiento_screen.dart';
import '../ui/perfil/views/cambiar_genero_screen.dart';
import '../ui/perfil/views/cambiar_nombre_screen.dart';
import '../ui/perfil/views/cambiar_telefono_screen.dart';
import '../ui/perfil/views/editar_perfil_screen.dart';
import '../ui/perfil/views/mas_screen.dart';

/// Rutas sin sesión.
const _publicas = {
  '/bienvenida',
  '/login',
  '/registro',
  '/recuperar',
  '/legal/terminos',
  '/legal/privacidad',
};

/// Rutas que solo tienen sentido sin sesión: con sesión se va al inicio.
const _soloSinSesion = {
  '/splash',
  '/bienvenida',
  '/login',
  '/registro',
  '/registro/codigo',
  '/recuperar',
  '/recuperar/codigo',
  '/recuperar/nueva',
  '/completar-perfil',
  '/registro/autorizacion',
  '/acceso-denegado',
};

/// Reglas de acceso (solo experiencia de usuario). La seguridad real está en
/// Firestore Rules y Cloud Functions, nunca en el cliente.
String? _redireccion(AuthViewModel auth, String ruta) {
  if (auth.perfilNoDisponible && ruta == '/biblia') return null;
  if (auth.perfilNoDisponible || auth.inicializando) {
    return ruta == '/splash' ? null : '/splash';
  }
  if (kDebugMode && ruta == '/dev/componentes') return null;

  final usuario = auth.usuario;

  // ---- Sin sesión ----
  if (usuario == null) {
    if (_publicas.contains(ruta)) return null;
    if (ruta == '/registro/codigo') {
      return auth.hayRegistroPendiente ? null : '/registro';
    }
    if (ruta == '/recuperar/codigo') {
      return auth.hayRecuperacionPendiente ? null : '/recuperar';
    }
    if (ruta == '/recuperar/nueva') {
      return auth.hayRecuperacionPendiente ? null : '/recuperar';
    }
    return '/bienvenida';
  }

  if (usuario.registroPendiente) {
    final permitida = ruta == '/registro/autorizacion' || ruta.startsWith('/legal/');
    return permitida ? null : '/registro/autorizacion';
  }

  // ---- Con sesión: perfil incompleto ----
  if (!usuario.perfilCompleto) {
    final permitida = ruta == '/completar-perfil' || ruta.startsWith('/legal/');
    return permitida ? null : '/completar-perfil';
  }

  // ---- Web: solo administradores ----
  if (kIsWeb && !usuario.esAdmin) {
    return ruta == '/acceso-denegado' ? null : '/acceso-denegado';
  }

  if (ruta == '/recuperar') return null;
  if (ruta == '/recuperar/codigo') {
    return auth.hayRecuperacionPendiente ? null : '/recuperar';
  }
  if (ruta == '/recuperar/nueva') {
    return auth.hayRecuperacionPendiente ? null : '/recuperar';
  }
  if (_soloSinSesion.contains(ruta)) return '/inicio';
  if (ruta.startsWith('/lider') && !(usuario.esLider || usuario.esAdmin)) {
    return '/acceso-denegado';
  }
  if (ruta.startsWith('/editor') && !(usuario.esEditor || usuario.esAdmin)) {
    return '/acceso-denegado';
  }
  if (ruta.startsWith('/admin') && !usuario.esAdmin) {
    return '/acceso-denegado';
  }
  return null;
}

GoRouter crearRouter(AuthViewModel auth) => GoRouter(
  initialLocation: '/splash',
  refreshListenable: auth,
  redirect: (context, state) => _redireccion(auth, state.matchedLocation),
  routes: [
    // ---- Auth ----
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/bienvenida', builder: (_, _) => const BienvenidaScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/registro', builder: (_, _) => const RegistroScreen()),
    GoRoute(
      path: '/registro/codigo',
      builder: (_, _) => const OtpScreen(flujo: FlujoOtp.registro),
    ),
    GoRoute(
      path: '/registro/autorizacion',
      builder: (_, _) => const AutorizacionParentalScreen(),
    ),
    GoRoute(
      path: '/recuperar',
      builder: (_, _) => const RecuperarContrasenaScreen(),
    ),
    GoRoute(
      path: '/recuperar/codigo',
      builder: (_, _) => const OtpScreen(flujo: FlujoOtp.recuperacion),
    ),
    GoRoute(
      path: '/recuperar/nueva',
      builder: (_, _) => const CambiarContrasenaScreen(),
    ),
    GoRoute(
      path: '/completar-perfil',
      builder: (_, _) => const CompletarPerfilScreen(),
    ),
    GoRoute(
      path: '/acceso-denegado',
      builder: (_, _) => const AccesoDenegadoScreen(),
    ),

    // ---- Gestión de ministerios (líder) ----
    GoRoute(path: '/lider', builder: (_, _) => const PanelLiderScreen()),
    GoRoute(
      path: '/lider/ministerios/:id',
      builder: (context, state) {
        final ministerio = state.extra;
        return ChangeNotifierProvider(
          create: (context) => MinisterioGestionViewModel(
            context.read<MinisterioGestionRepository>(),
          ),
          child: GestionMinisterioScreen(
            id: state.pathParameters['id']!,
            nombre: ministerio is MinisterioGestion ? ministerio.nombre : '',
          ),
        );
      },
    ),
    GoRoute(
      path: '/editor',
      builder: (_, _) => const EditorPublicacionesScreen(),
    ),
    GoRoute(
      path: '/editor/formulario',
      builder: (context, state) {
        final args = state.extra;
        if (args is! EditorFormularioArgs) {
          return const AccesoDenegadoScreen();
        }
        return ChangeNotifierProvider(
          create: (context) =>
              EditorViewModel(context.read<EditorRepository>()),
          child: EditorPublicacionFormScreen(args: args),
        );
      },
    ),

    // ---- Legal ----
    GoRoute(
      path: '/legal/terminos',
      builder: (_, _) => _legal(TipoLegal.terminos),
    ),
    GoRoute(
      path: '/legal/privacidad',
      builder: (_, _) => _legal(TipoLegal.privacidad),
    ),

    // ---- Panel admin ----
    GoRoute(path: '/admin', builder: (_, _) => const AdminPanelScreen()),

    // ---- Pestañas principales (con barra inferior en móvil y riel en web) ----
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AvisosDeSesion(
        child: AppShell(navigationShell: shell),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/inicio', builder: (_, _) => const InicioScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/eventos',
              builder: (_, _) => const EventosScreen(),
              routes: [
                GoRoute(
                  path: ':idEvento',
                  builder: (_, state) => EventoDetalleScreen(
                    idEvento: state.pathParameters['idEvento']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/predicas',
              builder: (_, _) => const PredicasScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ministerios',
              builder: (_, _) => const MinisteriosScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/mas', builder: (_, _) => const MasScreen())],
        ),
      ],
    ),

    // ---- Pantallas de detalle y secundarias (cubren la navegación) ----
    GoRoute(
      path: '/ministerios/:id',
      builder: (_, s) => MinisterioDetalleScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(path: '/boletin', builder: (_, _) => const BoletinScreen()),
    GoRoute(
      path: '/boletin/:id',
      builder: (_, s) => PublicacionDetalleScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/biblia',
      builder: (_, _) => BibliaScreen(soloLectura: auth.perfilNoDisponible),
    ),
    GoRoute(path: '/oraciones', builder: (_, _) => const OracionesScreen()),
    GoRoute(
      path: '/oraciones/mias',
      builder: (_, _) => const MisPeticionesScreen(),
    ),
    GoRoute(path: '/ofrendas', builder: (_, _) => const OfrendasScreen()),
    GoRoute(
      path: '/notificaciones',
      builder: (_, _) => const NotificacionesScreen(),
    ),

    GoRoute(
      path: '/perfil/editar',
      builder: (_, _) => const EditarPerfilScreen(),
    ),
    ShellRoute(
      builder: (ctx, state, child) => _PerfilConBarra(child: child),
      routes: [
        GoRoute(
          path: '/perfil/nombre',
          builder: (_, _) => const CambiarNombreScreen(),
        ),
        GoRoute(
          path: '/perfil/telefono',
          builder: (_, _) => const CambiarTelefonoScreen(),
        ),
        GoRoute(
          path: '/perfil/fecha-nacimiento',
          builder: (_, _) => const CambiarFechaNacimientoScreen(),
        ),
        GoRoute(
          path: '/perfil/genero',
          builder: (_, _) => const CambiarGeneroScreen(),
        ),
        GoRoute(
          path: '/configuracion',
          builder: (_, _) => const ConfiguracionScreen(),
        ),
        GoRoute(
          path: '/configuracion/notificaciones',
          builder: (_, _) => const NotificacionesConfigScreen(),
        ),
        GoRoute(
          path: '/configuracion/seguridad',
          builder: (_, _) => const SeguridadScreen(),
        ),
        GoRoute(
          path: '/configuracion/idioma',
          builder: (_, _) => const IdiomaScreen(),
        ),
        GoRoute(
          path: '/configuracion/apariencia',
          builder: (_, _) => const AparienciaScreen(),
        ),
        GoRoute(
          path: '/configuracion/familia',
          builder: (_, _) => const FamiliaScreen(),
        ),
        GoRoute(
          path: '/configuracion/familia/miembros',
          builder: (_, _) => const MiembrosFamiliaScreen(),
        ),
        GoRoute(
          path: '/configuracion/familia/direccion',
          builder: (_, _) => const DireccionScreen(),
        ),
        GoRoute(
          path: '/configuracion/familia/contacto',
          builder: (_, _) => const ContactoEmergenciaScreen(),
        ),
      ],
    ),
    // Solo existe en debug.
    if (kDebugMode)
      GoRoute(
        path: '/dev/componentes',
        builder: (_, _) => const GaleriaComponentesScreen(),
      ),
  ],
);

Widget _legal(TipoLegal tipo) => ChangeNotifierProvider(
  create: (ctx) => LegalViewModel(ctx.read<LegalRepository>())..cargar(tipo),
  child: LegalScreen(tipo: tipo),
);

class _PerfilConBarra extends StatelessWidget {
  const _PerfilConBarra({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 900) return ConMiniReproductor(child: child);
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: ConMiniReproductor(child: child),
      bottomNavigationBar: AppBottomNav(
        indiceActual: 4,
        onSeleccion: (i) => context.go(
          const ['/inicio', '/eventos', '/predicas', '/ministerios', '/mas'][i],
        ),
        items: [
          AppBottomNavItem(icono: AppIcons.navInicio, etiqueta: l.navInicio),
          AppBottomNavItem(icono: AppIcons.navEventos, etiqueta: l.navEventos),
          AppBottomNavItem(
            icono: AppIcons.navPredicas,
            etiqueta: l.navPredicas,
          ),
          AppBottomNavItem(
            icono: AppIcons.navMinisterios,
            etiqueta: l.navMinisterios,
          ),
          AppBottomNavItem(icono: AppIcons.navMas, etiqueta: l.navMas),
        ],
      ),
    );
  }
}
