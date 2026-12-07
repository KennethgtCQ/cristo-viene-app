import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'config/dependencies.dart';
import 'data/services/preferencias_service.dart';
import 'firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
    builder: (context, snapshot) => snapshot.data ?? MaterialApp(
      home: Scaffold(body: Center(child: snapshot.hasError
        ? TextButton(onPressed: () => setState(() => inicio = iniciar()),
            child: const Text('No se pudo iniciar. Reintentar'))
        : const CircularProgressIndicator()))),
  );
}

Future<Widget> iniciar() async {
  WidgetsFlutterBinding.ensureInitialized();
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
