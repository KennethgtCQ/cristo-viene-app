import 'package:flutter/material.dart';

import '../../data/repositories/contenido_repository.dart';

class EsqueletoLista extends StatelessWidget {
  const EsqueletoLista({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Cargando',
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final ancho in [1.0, 0.65])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FractionallySizedBox(
                widthFactor: ancho,
                child: Container(
                  height: 15,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class ListaPaginada<T> extends StatefulWidget {
  const ListaPaginada({
    super.key,
    this.porScroll = false,
    required this.primera,
    required this.id,
    required this.builder,
  });
  final bool porScroll;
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
    final pie = cargando
        ? const EsqueletoLista()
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
