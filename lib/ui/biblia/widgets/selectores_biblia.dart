import 'package:flutter/material.dart';

import '../../../data/services/biblia/biblia_service.dart';

typedef Pasaje = ({int libro, int cap});

class SelectorLibros extends StatefulWidget {
  const SelectorLibros({
    super.key,
    required this.libros,
    required this.actual,
    required this.recientes,
  });
  final List<Libro> libros;
  final Pasaje actual;
  final List<Pasaje> recientes;

  @override
  State<SelectorLibros> createState() => _SelectorLibrosState();
}

class _SelectorLibrosState extends State<SelectorLibros> {
  int? expandido;
  late final scroll = ScrollController(
    initialScrollOffset:
        (widget.actual.libro - 2).clamp(0, widget.libros.length) * 52.0,
  );
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Column(
      children: [
        const EncabezadoSelector('Libros'),
        Expanded(
          child: ListView.builder(
            controller: scroll,
            itemCount: widget.libros.length,
            itemBuilder: (context, i) {
              final abierto = expandido == i;
              return Column(
                children: [
                  Material(
                    color: i == widget.actual.libro && !abierto
                        ? colores.surfaceContainerHighest
                        : Colors.transparent,
                    child: InkWell(
                      onTap: () =>
                          setState(() => expandido = abierto ? null : i),
                      child: Container(
                        alignment: Alignment.centerLeft,
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          widget.libros[i].nombre,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ),
                  if (abierto)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: LayoutBuilder(
                        builder: (_, size) {
                          final columnas = (size.maxWidth / 48).floor().clamp(
                            1,
                            5,
                          );
                          return Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: List.generate(
                              widget.libros[i].capitulos.length,
                              (c) {
                                final elegido =
                                    i == widget.actual.libro &&
                                    c == widget.actual.cap;
                                return SizedBox(
                                  width:
                                      (size.maxWidth - 4 * (columnas - 1)) /
                                      columnas,
                                  child: Material(
                                    color: elegido
                                        ? colores.onSurface
                                        : colores.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => Navigator.pop(context, (
                                        libro: i,
                                        cap: c,
                                      )),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 48,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${c + 1}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: elegido
                                                  ? colores.surface
                                                  : colores.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (expandido == null && widget.recientes.isNotEmpty) ...[
          const Divider(height: 1),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 12, 18, 4),
              child: Text(
                'Recientes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                for (final p in widget.recientes)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        '${widget.libros[p.libro].nombre} ${p.cap + 1}',
                      ),
                      onPressed: () => Navigator.pop(context, p),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class EncabezadoSelector extends StatelessWidget {
  const EncabezadoSelector(this.titulo, {super.key});
  final String titulo;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: kToolbarHeight,
        child: NavigationToolbar(
          leading: const CloseButton(),
          middle: Text(titulo, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      const Divider(height: 1),
    ],
  );
}

class SelectorVersiones extends StatelessWidget {
  const SelectorVersiones({
    super.key,
    required this.catalogo,
    required this.actual,
    required this.disponibles,
  });
  final Datos catalogo;
  final String actual;
  final Set<String> disponibles;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Column(
      children: [
        const EncabezadoSelector('Mis versiones'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final id in {...catalogo.keys, actual})
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: id == actual
                        ? colores.surfaceContainerHighest
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    leading: Container(
                      width: 55,
                      height: 55,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colores.surfaceContainer,
                        border: Border.all(color: colores.outlineVariant),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        id,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(catalogo[id]?['nombre'] ?? id),
                    subtitle: Text(
                      id == actual
                          ? 'En lectura · Sin conexión'
                          : disponibles.contains(id)
                          ? 'Disponible sin conexión'
                          : 'Descargar · ${((catalogo[id]?['tamanioBytes'] ?? 0) / 1000000).toStringAsFixed(1)} MB',
                    ),
                    trailing: Icon(
                      id == actual
                          ? Icons.check_circle_outline
                          : disponibles.contains(id)
                          ? Icons.offline_pin_outlined
                          : Icons.cloud_download_outlined,
                    ),
                    onTap: () => Navigator.pop(context, id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
