import 'core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'data/services/audio_predicas.dart';
import 'core/theme/app_theme.dart';
import 'ui/biblia/views/biblia_screen.dart';
import 'config/dependencies.dart';
import 'data/services/preferencias_service.dart';
import 'firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  runApp(const _Arranque());
}

class _Arranque extends StatefulWidget {
  const _Arranque();
  @override
  State<_Arranque> createState() => _ArranqueState();
}

class _ArranqueState extends State<_Arranque> {
  late Future<Widget> inicio = iniciar();
  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: inicio,
    builder: (context, snapshot) =>
        snapshot.data ??
        MaterialApp(
          theme: AppTheme.claro(null),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: snapshot.hasError
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => setState(() => inicio = iniciar()),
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

Future<Widget> iniciar() async {
  await AudioPredicas.iniciar();
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (firebaseOptions != null && Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: firebaseOptions);
  }
  // Necesario para formatear fechas en español e inglés (DateFormat).
  await initializeDateFormatting('es');
  await initializeDateFormatting('en');
  final preferencias = await PreferenciasService.cargar();
  return CristoVieneApp(dependencias: dependencias(preferencias));
}
