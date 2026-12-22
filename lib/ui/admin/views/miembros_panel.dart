import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/lista_paginada.dart';
import '../../../data/models/admin_registro.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../l10n/app_localizations.dart';

String _nombre(AdminRegistro m) => [
  'nombre',
  'primerApellido',
  'segundoApellido',
].map((k) => m.texto(k)).where((s) => s.isNotEmpty).join(' ');
String _evento(AdminRegistro m) =>
    m.texto('tituloEvento', m.texto('idEvento', '—'));
String _fecha(Object? valor) {
  final d = valor is Timestamp ? valor.toDate() : valor;
  return d is DateTime
      ? DateFormat('dd/MM/yyyy HH:mm').format(d.toLocal())
      : '—';
}

class MiembrosPanel extends StatefulWidget {
  const MiembrosPanel({super.key});
  @override
  State<MiembrosPanel> createState() => _MiembrosPanelState();
}

class _MiembrosPanelState extends State<MiembrosPanel> {
  final texto = TextEditingController();
  String buscar = '';
  AdminRegistro? evento;
  DateTimeRange? rango;
  int revision = 0;
  late final repo = context.read<AdminRepository>();
  late final fotos = _Fotos(repo);
  @override
  void dispose() {
    texto.dispose();
    super.dispose();
  }

  void aplicar() {
    setState(() {
      buscar = texto.text.trim();
      revision++;
    });
  }

  Future<void> fechas() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: rango,
    );
    if (!mounted || r == null) return;
    rango = r;
    aplicar();
  }

  Future<void> filtrarEvento() async {
    final l = AppLocalizations.of(context);
    final elegido = await showDialog<AdminRegistro>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.memEvento),
        content: SizedBox(
          width: 440,
          height: 380,
          child: ListaPaginada<AdminRegistro>(
            primera: repo.eventosMembresia,
            id: (e) => e.id,
            builder: (_, items, pie) => ListView(
              children: [
                if (items.isEmpty) Text(l.memVacio),
                for (final e in items)
                  ListTile(
                    title: Text(e.texto('titulo', e.id)),
                    subtitle: Text(_fecha(e.datos['fecha'])),
                    onTap: () => Navigator.pop(ctx, e),
                  ),
                pie,
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cerrar),
          ),
        ],
      ),
    );
    if (!mounted || elegido == null) return;
    evento = elegido;
    aplicar();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = DateFormat('dd/MM/yy');
    return ListaPaginada<AdminRegistro>(
      key: ValueKey(revision),
      primera: () => repo.miembros(
        buscar: buscar,
        evento: evento?.id,
        desde: rango?.start,
        hasta: rango?.end,
      ),
      id: (m) => '${m.texto("idUsuario")}/${m.id}',
      builder: (ctx, items, pie) => ListView.builder(
        itemCount: items.length + 2,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: texto,
                    onSubmitted: (_) => aplicar(),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l.memBuscar,
                      suffixIcon: IconButton(
                        tooltip: l.buscar,
                        onPressed: aplicar,
                        icon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton(
                        onPressed: filtrarEvento,
                        child: Text(evento?.texto('titulo') ?? l.memEvento),
                      ),
                      OutlinedButton(
                        onPressed: fechas,
                        child: Text(
                          rango == null
                              ? l.memFiltrar
                              : '${fmt.format(rango!.start)} – ${fmt.format(rango!.end)}',
                        ),
                      ),
                      if (evento != null || rango != null || buscar.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            texto.clear();
                            evento = null;
                            rango = null;
                            aplicar();
                          },
                          child: Text(l.memLimpiar),
                        ),
                      IconButton(
                        tooltip: l.memActualizar,
                        onPressed: aplicar,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  if (evento != null) Text(l.memHistorial),
                  if (items.isEmpty) Text(l.memVacio),
                ],
              ),
            );
          }
          if (i > items.length) return pie;
          final m = items[i - 1];
          return Card(
            key: ValueKey(m.texto('fotoRuta', m.id)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (_, box) {
                  final datos = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nombre(m),
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      SelectableText(m.texto('correoElectronico', '—')),
                      SelectableText(m.texto('telefono', '—')),
                    ],
                  );
                  final fechas = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _evento(m),
                        style: Theme.of(ctx).textTheme.titleSmall,
                      ),
                      if (m.booleano('recuperado')) Text(l.memRecuperado),
                      Text(
                        '${evento == null ? l.memRegistro : l.memFormulario}: ${_fecha(m.datos["fechaCreacion"])}',
                      ),
                      if (evento == null)
                        Text(
                          '${l.memActualizacion}: ${_fecha(m.datos["fechaActualizacion"])}',
                        ),
                    ],
                  );
                  final boton = FilledButton.tonal(
                    onPressed: () => _detalle(ctx, fotos, m, evento == null),
                    child: Text(l.memRespuestas),
                  );
                  final identidad = Row(
                    children: [
                      _Foto(fotos, m),
                      const SizedBox(width: 12),
                      Expanded(child: datos),
                    ],
                  );
                  if (box.maxWidth < 800) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        identidad,
                        const SizedBox(height: 12),
                        fechas,
                        const SizedBox(height: 12),
                        boton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: identidad),
                      const SizedBox(width: 14),
                      Expanded(child: fechas),
                      boton,
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

// Caché privada del panel, sin persistir fotografías en disco.
class _Fotos {
  _Fotos(this.repo);
  final AdminRepository repo;
  final _cache = <String, Future<Uint8List?>>{};

  Future<Uint8List?> obtener(String ruta) {
    final previa = _cache.remove(ruta);
    if (_cache.length >= 25) _cache.remove(_cache.keys.first);
    return _cache[ruta] =
        previa ??
        repo.fotoMiembro(ruta).catchError((Object error) {
          _cache.remove(ruta);
          throw error;
        });
  }
}

class _Foto extends StatefulWidget {
  const _Foto(this.fotos, this.m, {this.size = 52});
  final _Fotos fotos;
  final AdminRegistro m;
  final double size;
  @override
  State<_Foto> createState() => _FotoState();
}

class _FotoState extends State<_Foto> {
  late Future<Uint8List?>? foto = widget.m.texto('fotoRuta').isEmpty
      ? null
      : widget.fotos.obtener(widget.m.texto('fotoRuta'));
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox.square(
      dimension: widget.size,
      child: FutureBuilder<Uint8List?>(
        future: foto,
        builder: (context, s) => s.hasError
            ? IconButton(
                tooltip: AppLocalizations.of(context).reintentar,
                onPressed: () => setState(() {
                  foto = widget.fotos.obtener(widget.m.texto('fotoRuta'));
                }),
                icon: const Icon(Icons.refresh),
              )
            : s.data == null
            ? const Icon(Icons.person_outline)
            : Image.memory(
                s.data!,
                fit: BoxFit.cover,
                cacheWidth: 320,
                errorBuilder: (_, e, st) => const Icon(Icons.person_outline),
              ),
      ),
    ),
  );
}

void _detalle(
  BuildContext context,
  _Fotos fotos,
  AdminRegistro m,
  bool actual,
) {
  final l = AppLocalizations.of(context);
  final d = m.datos;
  final zona = d['direccion'];
  String valor(Object? v) {
    if (v is bool) return v ? l.memSi : l.memNo;
    if (v is List) return v.isEmpty ? '—' : v.join(', ');
    return v?.toString() ?? '—';
  }

  final campos = {
    l.memEvento: _evento(m),
    if (m.booleano('recuperado'))
      l.memRecuperado: _fecha(d['fechaCreacion'])
    else
      (actual ? l.memRegistro : l.memFormulario): _fecha(d['fechaCreacion']),
    if (actual) l.memActualizacion: _fecha(d['fechaActualizacion']),
    l.correoElectronico: d['correoElectronico'],
    l.telefonoLabel: d['telefono'],
    l.direccion: zona is Map
        ? [
            'provincia',
            'canton',
            'distrito',
          ].map((k) => zona[k]).whereType<String>().join(', ')
        : zona,
    l.memCivil: d['estadoCivil'],
    l.memDesde: d['asisteDesde'],
    l.memBautizo: d['bautizado'],
    l.memRecibe: d['recibeDiscipulado'],
    l.memGrupo: d['grupos'],
    l.memDa: d['daDiscipulado'],
    l.memSirve: d['sirve'],
    l.memEquipo: d['ministerios'],
  };
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(_nombre(m)),
      scrollable: true,
      content: SizedBox(
        width: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Foto(fotos, m, size: 128),
            for (final e in campos.entries)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.key, style: Theme.of(ctx).textTheme.labelMedium),
                    SelectableText(valor(e.value)),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (actual)
          TextButton(
            onPressed: () => _historial(ctx, fotos, m.id),
            child: Text(l.memHistorial),
          ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cerrar)),
      ],
    ),
  );
}

void _historial(BuildContext context, _Fotos fotos, String uid) {
  final l = AppLocalizations.of(context);
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.memHistorial),
      content: SizedBox(
        width: 460,
        height: 360,
        child: ListaPaginada<AdminRegistro>(
          primera: () => fotos.repo.formularios(uid),
          id: (m) => m.id,
          builder: (_, items, pie) => ListView(
            children: [
              if (items.isEmpty) Text(l.memVacio),
              for (final m in items)
                ListTile(
                  title: Text(_evento(m)),
                  subtitle: Text(
                    [
                      if (m.booleano('recuperado')) l.memRecuperado,
                      _fecha(m.datos['fechaCreacion']),
                    ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _detalle(ctx, fotos, m, false),
                ),
              pie,
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cerrar)),
      ],
    ),
  );
}
