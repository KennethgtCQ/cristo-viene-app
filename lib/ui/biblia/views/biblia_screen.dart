import '../../../core/widgets/app_carga.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/placeholders.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../perfil/widgets/avatar_perfil.dart';
import '../widgets/lectura_capitulo.dart';
import '../widgets/selectores_biblia.dart';

import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';

import 'package:flutter/material.dart';

import '../../../data/services/biblia/biblia_service.dart';

class BibliaScreen extends StatefulWidget {
  const BibliaScreen({super.key, this.soloLectura = false, this.servicio});
  final BibliaService? servicio;
  final bool soloLectura;
  @override
  State<BibliaScreen> createState() => _BibliaState();
}

class _BibliaState extends State<BibliaScreen> {
  late final servicio = widget.servicio ?? BibliaService.instancia;
  List<Libro> libros = [];
  String version = 'NBLA';
  int libro = 0, cap = 0, verso = 1;
  final recientes = <Pasaje>[];
  bool portada = true;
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
      portada = false;
      final destino = (libro: b, cap: c);
      final anterior = (libro: libro, cap: cap);
      recientes.remove(anterior);
      recientes.insert(0, anterior);
      recientes.remove(destino);
      recientes.insert(0, destino);
      if (recientes.length > 8) recientes.removeLast();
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
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${libros[libro].nombre} ${cap + 1}:${v.etiqueta} · $version',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final (id, nombre, icono) in [
                    ('amarillo', 'Amarillo', Icons.circle),
                    ('azul', 'Azul', Icons.circle),
                    ('sinColor', 'Guardar', Icons.bookmark_outline),
                    ('nota', 'Nota', Icons.edit_note),
                    ('copiar', 'Copiar', Icons.copy),
                    ('', 'Quitar marca', Icons.format_color_reset),
                  ])
                    ActionChip(
                      avatar: Icon(
                        icono,
                        color: id == 'amarillo'
                            ? Colors.amber
                            : id == 'azul'
                            ? Colors.blue
                            : null,
                      ),
                      label: Text(nombre),
                      onPressed: () => Navigator.pop(ctx, id),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (accion == null || !mounted) return;
    try {
      if (accion == 'copiar') {
        await Clipboard.setData(
          ClipboardData(
            text:
                '${v.texto} (${libros[libro].nombre} ${cap + 1}:${v.etiqueta}, $version)',
          ),
        );
        if (mounted) aviso('Versículo copiado.');
        return;
      }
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

  Future<T?> panel<T>(Widget contenido) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => FractionallySizedBox(
      heightFactor: .90,
      child: SafeArea(top: false, child: contenido),
    ),
  );

  Future<void> elegirPasaje() async {
    final actual = (libro: libro, cap: cap);
    final elegido = await panel<Pasaje>(
      SelectorLibros(
        libros: libros,
        actual: actual,
        recientes: {actual, ...recientes}
            .where(
              (p) =>
                  p.libro < libros.length &&
                  p.cap < libros[p.libro].capitulos.length,
            )
            .toList(),
      ),
    );
    if (mounted && elegido != null) await ir(elegido.libro, elegido.cap);
  }

  Future<void> elegirVersion() async {
    final id = await panel<String>(
      SelectorVersiones(
        catalogo: widget.soloLectura
            ? {'NBLA': servicio.catalogo['NBLA']}
            : servicio.catalogo,
        actual: version,
        disponibles: {
          'NBLA',
          ...?servicio.prefs.getStringList('versionesDescargadas'),
        },
      ),
    );
    if (mounted && id != null && id != version) await cambiar(id);
  }

  @override
  Widget build(BuildContext context) {
    final listo = libros.isNotEmpty && !ocupado;
    final dia = portada && listo ? servicio.diario(libros) : null;
    final usuario = portada && !widget.soloLectura
        ? context.watch<AuthViewModel?>()?.usuario
        : null;
    final estiloSelector = TextButton.styleFrom(
      foregroundColor: context.tokens.principal,
      backgroundColor: context.tokens.campoFondo,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
    return PopScope(
      canPop: portada,
      onPopInvokedWithResult: (salio, _) {
        if (!salio && !portada) setState(() => portada = true);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () {
              if (!portada) {
                setState(() => portada = true);
              } else if (GoRouter.maybeOf(context) == null) {
                Navigator.of(context).maybePop();
              } else if (context.canPop()) {
                context.pop();
              } else {
                context.go('/inicio');
              }
            },
          ),
          titleSpacing: 0,
          centerTitle: portada,
          title: portada || !listo
              ? const Text('Biblia')
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: TextButton(
                        style: estiloSelector,
                        onPressed: elegirPasaje,
                        child: Text(
                          '${libros[libro].nombre} ${cap + 1}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      style: estiloSelector,
                      onPressed: elegirVersion,
                      child: Text(version),
                    ),
                  ],
                ),
          actions: [
            if (usuario != null)
              IconButton(
                tooltip: 'Mi perfil',
                onPressed: () => context.push('/mas'),
                icon: AvatarPerfil(
                  nombre: usuario.nombre,
                  fotoUrl: usuario.fotoUrl,
                  radio: 18,
                  mostrarBorde: false,
                ),
              ),
            if (listo && !portada)
              PopupMenuButton<String>(
                onSelected: (id) {
                  if (id == 'diario') {
                    final dia = servicio.diario(libros);
                    ir(dia.libro, dia.cap, dia.verso.numero);
                  } else {
                    biblioteca(id);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'diario',
                    child: Text('Versículo del día'),
                  ),
                  if (!widget.soloLectura) ...const [
                    PopupMenuItem(value: 'notas', child: Text('Mis notas')),
                    PopupMenuItem(
                      value: 'resaltados',
                      child: Text('Mis resaltados'),
                    ),
                    PopupMenuItem(
                      value: 'plan',
                      child: Text('Plan de lectura'),
                    ),
                  ],
                ],
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: ocupado
              ? const Center(child: AppCarga.pantalla())
              : libros.isEmpty
              ? Center(
                  child: TextButton(
                    onPressed: iniciar,
                    child: Text(error ?? 'Reintentar'),
                  ),
                )
              : dia != null
              ? Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      key: const PageStorageKey('portada-biblia'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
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
                                      : const AppImagen(
                                          url: AppPlaceholders.hero,
                                        ),
                                ),
                                Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(
                                    minHeight: 170,
                                  ),
                                  alignment: Alignment.bottomLeft,
                                  padding: const EdgeInsets.all(18),
                                  color: Colors.black54,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '“${dia.verso.texto}”',
                                        style: context.tokens.subtitulo
                                            .copyWith(color: Colors.white),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${libros[dia.libro].nombre} ${dia.cap + 1}:${dia.verso.etiqueta}',
                                        style: context.tokens.descripcion
                                            .copyWith(color: Colors.white),
                                      ),
                                    ],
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
                              if (i < libros.length - 1)
                                const Divider(height: 1),
                            ],
                          ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    ValueListenableBuilder<int>(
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
                            padding: const EdgeInsets.only(bottom: 80),
                            child: LecturaCapitulo(
                              key: ValueKey('$version-$libro-$cap'),
                              versiculos: libros[libro].capitulos[cap],
                              colores: colores,
                              claveDe: (numero) =>
                                  claves.putIfAbsent(numero, GlobalKey.new),
                              onTap: widget.soloLectura ? (_) {} : editar,
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _FlechaCapitulo(
                            tooltip: 'Capítulo anterior',
                            onPressed: cap > 0
                                ? () => ir(libro, cap - 1)
                                : libro > 0
                                ? () => ir(
                                    libro - 1,
                                    libros[libro - 1].capitulos.length - 1,
                                  )
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          _FlechaCapitulo(
                            tooltip: 'Capítulo siguiente',
                            onPressed: cap + 1 < libros[libro].capitulos.length
                                ? () => ir(libro, cap + 1)
                                : libro + 1 < libros.length
                                ? () => ir(libro + 1, 0)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _FlechaCapitulo extends StatelessWidget {
  const _FlechaCapitulo({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Icon icon;

  @override
  Widget build(BuildContext context) {
    final tema = context.tokens;
    final flecha = tema.esOscuro ? Colors.white : Colors.black;
    return Material(
      shape: const CircleBorder(),
      color: tema.esOscuro ? tema.accionSecundariaFondo : Colors.white,
      elevation: tema.esOscuro ? 0 : 4,
      shadowColor: Colors.black38,
      surfaceTintColor: Colors.transparent,
      child: IconButton(
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        color: flecha,
        disabledColor: flecha.withAlpha(96),
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
      ),
    );
  }
}
