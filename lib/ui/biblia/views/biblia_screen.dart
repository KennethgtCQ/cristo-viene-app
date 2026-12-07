import '../widgets/lectura_capitulo.dart';
import '../../../core/theme/app_tokens.dart';

import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_imagen.dart';
import '../../../core/constants/placeholders.dart';

import 'package:flutter/material.dart';

import '../../../data/services/biblia/biblia_service.dart';

class BibliaScreen extends StatefulWidget {
  const BibliaScreen({super.key, this.soloLectura = false});
  final bool soloLectura;
  @override
  State<BibliaScreen> createState() => _BibliaState();
}

class _BibliaState extends State<BibliaScreen> {
  final servicio = BibliaService.instancia;
  List<Libro> libros = [];
  String version = 'NBLA';
  int libro = 0, cap = 0, verso = 1;
  bool indice = true;
  bool ocupado = true;
  String? error;
  final claves = <int, GlobalKey>{};
  final ventana = GlobalKey();
  bool guardarPosicion(ScrollEndNotification aviso) {
    final area = ventana.currentContext?.findRenderObject() as RenderBox?;
    if (area == null || !area.hasSize) return false;
    final arriba = area.localToGlobal(Offset.zero).dy;
    final capitulo = libros[libro].capitulos[cap];
    if (capitulo.isEmpty) return false;
    var visible = capitulo.first.numero;
    for (final v in capitulo) {
      final box =
          claves[v.numero]?.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      if (box.localToGlobal(Offset.zero).dy > arriba) break;
      visible = v.numero;
    }
    if (visible != verso) {
      verso = visible;
      servicio.prefs.setInt('ultimoVersiculo', visible);
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    iniciar();
  }

  Future<void> iniciar() async {
    try {
      await servicio.iniciar();
      final prefs = servicio.prefs;
      libro = prefs.getInt('ultimoLibro') ?? 1;
      libro--;
      cap = (prefs.getInt('ultimoCapitulo') ?? 1) - 1;
      verso = prefs.getInt('ultimoVersiculo') ?? 1;
      final activa = prefs.getString('versionBibliaActiva') ?? 'NBLA';
      try {
        await abrir(widget.soloLectura ? 'NBLA' : activa);
      } catch (_) {
        await abrir('NBLA');
      }
      if (!widget.soloLectura) await servicio.actualizarCatalogo();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted && libros.isEmpty) {
        setState(() {
          error = 'No se pudo abrir la Biblia.';
          ocupado = false;
        });
      }
    }
  }

  Future<void> abrir(String id) async {
    final data = await servicio.abrir(id, recordar: !widget.soloLectura);
    if (!mounted) return;
    setState(() {
      libros = data;
      version = id;
      ocupado = false;
      error = null;
      libro = libro.clamp(0, data.length - 1);
      cap = cap.clamp(0, data[libro].capitulos.length - 1);
    });
    enfocar();
  }

  void enfocar() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final ctx = claves[verso]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.15);
  });
  Future<void> ir(int b, int c, [int v = 1]) async {
    setState(() {
      indice = false;
      libro = b;
      cap = c;
      verso = v;
    });
    enfocar();
    await Future.wait([
      servicio.prefs.setInt('ultimoLibro', b + 1),
      servicio.prefs.setInt('ultimoCapitulo', c + 1),
      servicio.prefs.setInt('ultimoVersiculo', v),
    ]);
  }

  Future<void> cambiar(String id) async {
    setState(() => ocupado = true);
    try {
      await abrir(id);
    } catch (_) {
      if (mounted) {
        setState(() => ocupado = false);
        aviso(
          'No se pudo cargar la versión. Comprueba tu conexión e inténtalo de nuevo.',
        );
      }
    }
  }

  void aviso(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  Future<void> editar(Verso v) async {
    ir(libro, cap, v.numero);
    final accion = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          for (final par in {
            'nota': 'Editar nota',
            'amarillo': 'Resaltar en amarillo',
            'azul': 'Resaltar en azul',
            'sinColor': 'Guardar marcador',
            '': 'Quitar resaltado o marcador',
          }.entries)
            ListTile(
              title: Text(par.value),
              onTap: () => Navigator.pop(ctx, par.key),
            ),
        ],
      ),
    );
    if (accion == null || !mounted) return;
    try {
      var valor = accion;
      if (accion == 'nota') {
        var texto = servicio.nota(version, libro + 1, cap + 1, v.numero);
        final res = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Nota'),
            content: TextFormField(
              initialValue: texto,
              maxLines: 4,
              onChanged: (s) => texto = s,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, ''),
                child: const Text('Eliminar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, texto.trim()),
                child: const Text('Guardar'),
              ),
            ],
          ),
        );
        if (res == null) return;
        valor = res;
      }
      await servicio.anotar(
        accion == 'nota' ? 'notas' : 'resaltados',
        version,
        libro + 1,
        cap + 1,
        v.numero,
        valor,
      );
    } catch (_) {
      if (mounted) aviso('No se pudo guardar el cambio.');
    }
  }

  Future<void> biblioteca(String tipo) async {
    if (tipo == 'plan') {
      await verPlan();
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ValueListenableBuilder<int>(
        valueListenable: servicio.cambios,
        builder: (ctx, _, child) {
          final docs = servicio.marcas(tipo);
          if (docs.isEmpty) {
            return Center(
              child: Text(
                tipo == 'notas'
                    ? 'Aún no tienes notas.'
                    : 'Aún no tienes resaltados.',
              ),
            );
          }
          return ListView(
            children: [
              for (final doc in docs)
                ListTile(
                  title: Text(
                    '${libros[doc["libro"] - 1].nombre} ${doc["capitulo"]}:${doc["versiculo"]} · ${doc["idVersion"]}',
                  ),
                  subtitle: Text(
                    doc[tipo == 'notas' ? 'texto' : 'color'] ?? '',
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await cambiar(doc['idVersion']);
                    if (mounted && version == doc['idVersion']) {
                      ir(
                        doc['libro'] - 1,
                        doc['capitulo'] - 1,
                        doc['versiculo'],
                      );
                    }
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> verPlan() async {
    try {
      final d = servicio.diasCompletados;
      if (d >= 1189) {
        aviso('Has completado el plan de lectura.');
        return;
      }
      int b = 0, c = d;
      while (c >= libros[b].capitulos.length) {
        c -= libros[b++].capitulos.length;
      }
      final res = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Plan de lectura · Día ${d + 1}'),
          content: Text(
            '${libros[b].nombre} ${c + 1}\n$d de 1189 capítulos completados',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'leer'),
              child: const Text('Leer capítulo'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'completar'),
              child: const Text('Marcar como leído'),
            ),
          ],
        ),
      );
      if (res == 'leer' && mounted) await ir(b, c);
      if (res == 'completar') {
        await servicio.marcarDia(d);
        if (mounted) aviso('Progreso guardado.');
      }
    } catch (_) {
      if (mounted) {
        aviso('No se pudo actualizar el plan. Comprueba tu conexión.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dia = libros.isEmpty ? null : servicio.diario(libros);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: BackButton(
          onPressed: () {
            if (!indice) {
              setState(() => indice = true);
            } else if (GoRouter.maybeOf(context) == null) {
              Navigator.of(context).maybePop();
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go('/inicio');
            }
          },
        ),
        title: const Text('Biblia'),
        actions: [
          if (!widget.soloLectura && !ocupado && libros.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: biblioteca,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'notas', child: Text('Mis notas')),
                PopupMenuItem(
                  value: 'resaltados',
                  child: Text('Mis resaltados'),
                ),
                PopupMenuItem(value: 'plan', child: Text('Plan de lectura')),
              ],
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ocupado
            ? const Center(child: CircularProgressIndicator())
            : libros.isEmpty
            ? Center(
                child: TextButton(
                  onPressed: iniciar,
                  child: Text(error ?? 'Reintentar'),
                ),
              )
            : indice && dia != null
            ? ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  InkWell(
                    onTap: () => ir(dia.libro, dia.cap, dia.verso.numero),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          Positioned.fill(
                            child: widget.soloLectura
                                ? const ColoredBox(color: Colors.black54)
                                : const AppImagen(url: AppPlaceholders.hero),
                          ),
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 160),
                            alignment: Alignment.bottomLeft,
                            padding: const EdgeInsets.all(18),
                            color: Colors.black54,
                            child: Text(
                              '“${dia.verso.texto}”\n${libros[dia.libro].nombre} ${dia.cap + 1}:${dia.verso.etiqueta}',
                              style: context.tokens.campo.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(child: Text('Libros')),
                      TextButton(
                        onPressed: () => ir(libro, cap, verso),
                        child: const Text('Continuar lectura'),
                      ),
                    ],
                  ),
                  for (int i = 0; i < libros.length; i++)
                    Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(libros[i].nombre),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => ir(i, 0),
                        ),
                        if (i < libros.length - 1) const Divider(height: 1),
                      ],
                    ),
                ],
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.tokens.campoFondo,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: DropdownButtonHideUnderline(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            children: [
                              DropdownButton<int>(
                                value: libro,
                                items: [
                                  for (int i = 0; i < libros.length; i++)
                                    DropdownMenuItem(
                                      value: i,
                                      child: Text(libros[i].nombre),
                                    ),
                                ],
                                onChanged: (i) {
                                  if (i != null) ir(i, 0);
                                },
                              ),
                              DropdownButton<int>(
                                value: cap,
                                items: [
                                  for (
                                    int i = 0;
                                    i < libros[libro].capitulos.length;
                                    i++
                                  )
                                    DropdownMenuItem(
                                      value: i,
                                      child: Text('Cap. ${i + 1}'),
                                    ),
                                ],
                                onChanged: (i) {
                                  if (i != null) ir(libro, i);
                                },
                              ),
                              DropdownButton<String>(
                                value: version,
                                items: [
                                  for (final id in {
                                    if (!widget.soloLectura)
                                      ...servicio.catalogo.keys,
                                    version,
                                  })
                                    DropdownMenuItem(
                                      value: id,
                                      child: Text(
                                        id == 'NBLA' ||
                                                (servicio.prefs.getStringList(
                                                          'versionesDescargadas',
                                                        ) ??
                                                        [])
                                                    .contains(id)
                                            ? id
                                            : '$id · ${((servicio.catalogo[id]?['tamanioBytes'] ?? 0) / 1000000).toStringAsFixed(1)} MB',
                                      ),
                                    ),
                                ],
                                onChanged: (id) {
                                  if (id != null) cambiar(id);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<int>(
                      valueListenable: servicio.cambios,
                      builder: (ctx, _, child) {
                        final colores = <int, String>{
                          for (final d
                              in widget.soloLectura
                                  ? <Datos>[]
                                  : servicio.marcas('resaltados'))
                            if (d['idVersion'] == version &&
                                d['libro'] == libro + 1 &&
                                d['capitulo'] == cap + 1)
                              d['versiculo'] as int: d['color'] as String,
                        };
                        return NotificationListener<ScrollEndNotification>(
                          key: ventana,
                          onNotification: guardarPosicion,
                          child: SingleChildScrollView(
                            key: ValueKey('$version-$libro-$cap'),
                            child: Column(
                              children: [
                                LecturaCapitulo(
                                  key: ValueKey('$version-$libro-$cap'),
                                  versiculos: libros[libro].capitulos[cap],
                                  colores: colores,
                                  claveDe: (numero) =>
                                      claves.putIfAbsent(numero, GlobalKey.new),
                                  onTap: widget.soloLectura ? (_) {} : editar,
                                ),
                                if (cap + 1 < libros[libro].capitulos.length ||
                                    libro + 1 < libros.length)
                                  TextButton(
                                    onPressed: () =>
                                        cap + 1 < libros[libro].capitulos.length
                                        ? ir(libro, cap + 1)
                                        : ir(libro + 1, 0),
                                    child: const Text('Capítulo siguiente'),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
