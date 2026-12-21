import 'app_carga.dart';
import 'esqueleto.dart';

import 'package:flutter/material.dart';

import '../../data/repositories/contenido_repository.dart';

class ListaPaginada<T> extends StatefulWidget {
  const ListaPaginada({
    super.key,
    this.porScroll = false,
    this.cargaDePantalla = false,
    this.esqueleto,
    required this.primera,
    required this.id,
    required this.builder,
  });
  final bool porScroll;
  final bool cargaDePantalla;
  final EsqueletoLista? esqueleto;
  final Future<Pagina<T>> Function() primera;
  final String Function(T) id;
  final Widget Function(BuildContext, List<T>, Widget) builder;
  @override
  State<ListaPaginada<T>> createState() => _ListaPaginadaState<T>();
}

class _ListaPaginadaState<T> extends State<ListaPaginada<T>> {
  final items = <String, T>{};
  Future<Pagina<T>> Function()? siguiente;
  bool cargando = false, error = false;
  @override
  void initState() {
    super.initState();
    siguiente = widget.primera;
    cargar();
  }

  Future<void> cargar() async {
    final obtener = siguiente;
    if (obtener == null || cargando) return;
    setState(() {
      cargando = true;
      error = false;
    });
    try {
      final pagina = await obtener();
      if (!mounted) return;
      for (final item in pagina.items) {
        items[widget.id(item)] = item;
      }
      siguiente = pagina.siguiente;
    } catch (_) {
      error = true;
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esqueleto = widget.esqueleto;
    if (items.isEmpty && cargando) {
      if (esqueleto != null) return esqueleto;
      if (widget.cargaDePantalla) {
        return const Center(child: AppCarga.pantalla());
      }
    }
    final pie = cargando
        ? esqueleto == null
              ? const AppCarga()
              : EsqueletoTarjeta(esqueleto.tipo)
        : siguiente == null
        ? const SizedBox.shrink()
        : TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: cargar,
            child: Text(error ? 'Reintentar' : 'Cargar más'),
          );
    if (items.isEmpty && (error || cargando)) return Center(child: pie);
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (evento) {
        if (widget.porScroll &&
            evento.metrics.axis == Axis.vertical &&
            evento.metrics.extentAfter < 160 &&
            (evento.scrollDelta ?? 0) > 0 &&
            !cargando &&
            !error &&
            siguiente != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) cargar();
          });
        }
        return false;
      },
      child: widget.builder(context, items.values.toList(), pie),
    );
  }
}
