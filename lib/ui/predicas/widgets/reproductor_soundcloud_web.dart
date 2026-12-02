import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class ReproductorSoundCloud extends StatelessWidget {
  const ReproductorSoundCloud({
    super.key,
    required this.url,
    required this.titulo,
  });
  final Uri url;
  final String titulo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 180,
    child: HtmlElementView.fromTagName(
      tagName: 'iframe',
      onElementCreated: (element) {
        (element as web.HTMLIFrameElement)
          ..title = titulo
          ..src = url.toString()
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.border = '0';
      },
    ),
  );
}
