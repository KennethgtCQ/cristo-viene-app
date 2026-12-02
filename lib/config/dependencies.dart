import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/auth_repository_mock.dart';
import '../data/repositories/auth_repository_firebase.dart';
import '../data/repositories/contenido_repository.dart';
import '../data/repositories/contenido_repository_mock.dart';
import '../data/repositories/contenido_repository_firebase.dart';
import '../data/repositories/legal_repository.dart';
import '../data/repositories/legal_repository_hosting.dart';
import '../data/repositories/familia_repository.dart';
import '../data/repositories/familia_repository_mock.dart';
import '../data/repositories/familia_repository_firebase.dart';
import '../data/repositories/ministerio_gestion_repository.dart';
import '../data/repositories/ministerio_gestion_repository_firebase.dart';
import '../data/repositories/editor_repository.dart';
import '../data/repositories/editor_repository_firebase.dart';
import '../data/repositories/admin_repository.dart';
import '../data/repositories/admin_repository_firebase.dart';
import '../data/repositories/preferencias_repository.dart';
import '../data/services/preferencias_service.dart';
import '../data/services/auth_service.dart';
import '../data/services/otp_service.dart';
import '../data/services/usuario_service.dart';
import '../data/services/contenido_service.dart';
import '../data/services/ministerio_gestion_service.dart';
import '../data/services/editor_service.dart';
import '../data/services/admin_service.dart';
import '../ui/auth/view_models/auth_view_model.dart';
import '../ui/perfil/view_models/preferencias_view_model.dart';

/// Los mocks existen solo para trabajar la UI en debug. Una compilación
/// profile/release falla a propósito hasta conectar la implementación real.
AuthRepository _crearAuthRepository() {
  if (kDebugMode) return AuthRepositoryMock();
  throw UnimplementedError(
    'Conectar AuthRepositoryImpl (Firebase) antes de compilar release.',
  );
}



ContenidoRepository _crearContenidoRepository() {
  if (kDebugMode) return ContenidoRepositoryMock();
  throw UnimplementedError(
    'Conectar ContenidoRepositoryImpl (Firestore) antes de compilar release.',
  );
}

FamiliaRepository _crearFamiliaRepository() {
  if (kDebugMode) return FamiliaRepositoryMock();
  throw UnimplementedError(
    'Conectar FamiliaRepositoryImpl (Firestore) antes de compilar release.',
  );
}

/// Providers globales: Services -> Repositories -> ViewModels.
List<SingleChildWidget> dependencias(
  PreferenciasService preferenciasService,
) => [
  // Services
  Provider<PreferenciasService>.value(value: preferenciasService),

  // Repositories
  Provider<PreferenciasRepository>(
    create: (ctx) =>
        PreferenciasRepositoryImpl(ctx.read<PreferenciasService>()),
  ),
  Provider<AuthRepository>(
    create: (_) => Firebase.apps.isNotEmpty
        ? AuthRepositoryFirebase(
            auth: AuthService(FirebaseAuth.instance),
            otp: OtpService(FirebaseFunctions.instance),
            usuarios: UsuarioService(FirebaseFirestore.instance),
          )
        : _crearAuthRepository(),
  ),
  Provider<LegalRepository>(create: (_) => LegalRepositoryHosting()),
  Provider<ContenidoRepository>(
    create: (_) => Firebase.apps.isNotEmpty
        ? ContenidoRepositoryFirebase(
            contenido: ContenidoService(FirebaseFirestore.instance),
            auth: AuthService(FirebaseAuth.instance),
          )
        : _crearContenidoRepository(),
  ),
  Provider<FamiliaRepository>(create: (_) => Firebase.apps.isNotEmpty ? FamiliaRepositoryFirebase():_crearFamiliaRepository()),
  Provider<MinisterioGestionRepository>(
    create: (_) {
      if (Firebase.apps.isEmpty) {
        throw StateError(
          'Firebase debe estar configurado para usar el panel del líder.',
        );
      }
      final db = FirebaseFirestore.instance;
      return MinisterioGestionRepositoryFirebase(
        db,
        MinisterioGestionService(db, FirebaseAuth.instance),
      );
    },
  ),
  Provider<EditorRepository>(
    create: (_) {
      if (Firebase.apps.isEmpty) {
        throw StateError(
          'Firebase debe estar configurado para usar el panel del editor.',
        );
      }
      final db = FirebaseFirestore.instance;
      return EditorRepositoryFirebase(
        db,
        EditorService(db, FirebaseAuth.instance),
      );
    },
  ),
  Provider<AdminRepository>(
    create: (_) {
      if (Firebase.apps.isEmpty) {
        throw StateError(
          'Firebase debe estar configurado para el panel admin.',
        );
      }
      final db = FirebaseFirestore.instance;
      return AdminRepositoryFirebase(AdminService(db, FirebaseAuth.instance));
    },
  ),

  // ViewModels
  ChangeNotifierProvider(
    create: (ctx) => PreferenciasViewModel(ctx.read<PreferenciasRepository>()),
  ),
  ChangeNotifierProvider(
    create: (ctx) => AuthViewModel(ctx.read<AuthRepository>()),
  ),
];
