import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../l10n/app_localizations.dart';

class ReproductorSoundCloud extends StatefulWidget {
  const ReproductorSoundCloud({
    super.key,
    required this.url,
    required this.titulo,
  });
  final Uri url;
  final String titulo;

  @override
  State<ReproductorSoundCloud> createState() => _ReproductorSoundCloudState();
}

class _ReproductorSoundCloudState extends State<ReproductorSoundCloud> {
  WebViewController? _controlador;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    final controlador = WebViewController();
    _controlador = controlador;
    _cargar(controlador);
  }

  Future<void> _cargar(WebViewController controlador) async {
    try {
      await controlador.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controlador.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (!request.isMainFrame ||
                (uri?.scheme == 'https' && uri?.host == 'w.soundcloud.com')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _error = true);
            }
          },
        ),
      );
      if (mounted) await controlador.loadRequest(widget.url);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controlador = _controlador;
    if (controlador == null) return const SizedBox.shrink();
    if (_error) {
      return Text(AppLocalizations.of(context).predicaErrorSoundCloud);
    }
    return SizedBox(height: 180, child: WebViewWidget(controller: controlador));
  }
}
