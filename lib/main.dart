import 'core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'data/models/preferencias_locales.dart';
import 'data/repositories/preferencias_repository.dart';
import 'data/services/audio_predicas.dart';
import 'core/theme/app_theme.dart';
import 'ui/biblia/views/biblia_screen.dart';
import 'config/dependencies.dart';
import 'data/services/preferencias_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  PreferenciasService? preferencias;
  try {
    preferencias = await PreferenciasService.cargar();
  } catch (_) {
    // Mantener el reintento y la Biblia local si falla el almacenamiento.
  }
  runApp(Arranque(preferencias: preferencias));
}

class Arranque extends StatefulWidget {
  const Arranque({super.key, required this.preferencias});
  final PreferenciasService? preferencias;
  @override
  State<Arranque> createState() => _ArranqueState();
}

class _ArranqueState extends State<Arranque> {
  late final apariencia = widget.preferencias == null
      ? const PreferenciasLocales()
      : PreferenciasRepositoryImpl(widget.preferencias!).leer();
  late final acento = apariencia.colorAcento == null
      ? null
      : Color(apariencia.colorAcento!);
  late Future<Widget> inicio = iniciar(widget.preferencias);
  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: inicio,
    builder: (context, snapshot) =>
        snapshot.data ??
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.claro(acento),
          darkTheme: AppTheme.oscuro(acento),
          themeMode: temaDeApp(apariencia.tema),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: snapshot.hasError
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => setState(
                              () => inicio = iniciar(widget.preferencias),
                            ),
                            child: const Text('No se pudo iniciar. Reintentar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const BibliaScreen(soloLectura: true),
                              ),
                            ),
                            child: const Text('Leer la Biblia incluida'),
                          ),
                        ],
                      )
                    : const AppCarga.pantalla(),
              ),
            ),
          ),
        ),
  );
}

Future<Widget> iniciar(PreferenciasService? guardadas) async {
  final preferencias = guardadas ?? await PreferenciasService.cargar();
  await AudioPredicas.iniciar();
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (firebaseOptions != null && Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: firebaseOptions);
  }
  // Necesario para formatear fechas en español e inglés (DateFormat).
  await initializeDateFormatting('es');
  await initializeDateFormatting('en');
  return CristoVieneApp(dependencias: dependencias(preferencias));
}
