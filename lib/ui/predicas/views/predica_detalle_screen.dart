import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/contenido.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/reproductor_soundcloud.dart'
    if (dart.library.js_interop) '../widgets/reproductor_soundcloud_web.dart';

class PredicaDetalleScreen extends StatelessWidget {
  const PredicaDetalleScreen({super.key, required this.predica});
  final Predica predica;

  Future<void> _abrir(BuildContext context, Uri enlace) async {
    try {
      if (await launchUrl(enlace, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // El navegador o la aplicación de destino no están disponibles.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).predicaErrorSoundCloud),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enlace = Uri.parse(predica.permalink);
    final reproductor = Uri.https('w.soundcloud.com', '/player/', {
      'url': enlace.toString(),
      'auto_play': 'false',
      'show_user': 'true',
      'download': 'false',
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPredicas)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              predica.titulo,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (predica.serie.isNotEmpty) Text(predica.serie),
            if (predica.autor.isNotEmpty) Text(predica.autor),
            const SizedBox(height: 16),
            ReproductorSoundCloud(url: reproductor, titulo: predica.titulo),
            TextButton.icon(
              onPressed: () => _abrir(context, enlace),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.predicaAbrirSoundCloud),
            ),
            Text(l10n.predicaFuenteSoundCloud, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
