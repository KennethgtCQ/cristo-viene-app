import '../../../core/widgets/app_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_agregar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/ministerio_gestion.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/ministerio_gestion_view_model.dart';

class GestionMinisterioScreen extends StatefulWidget {
  const GestionMinisterioScreen({
    super.key,
    required this.id,
    this.nombre = '',
  });

  final String id;
  final String nombre;

  @override
  State<GestionMinisterioScreen> createState() =>
      _GestionMinisterioScreenState();
}

class _GestionMinisterioScreenState extends State<GestionMinisterioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    final vm = context.read<MinisterioGestionViewModel>();
    await vm.cargarMiembros(widget.id);
    if (!mounted) return;
    await vm.cargarReuniones(widget.id);
    if (!mounted) return;
    await vm.cargarEventos(widget.id);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<MinisterioGestionViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: widget.nombre.isEmpty
                  ? l10n.verPanelMinisterio
                  : widget.nombre,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/lider'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                4,
                AppSizes.paddingPantalla,
                12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _Metrica(
                      titulo: l10n.miembrosActivos,
                      cantidad: vm.miembros
                          .where((m) => m.estado == 'activo')
                          .length,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Metrica(
                      titulo: l10n.solicitudesPendientes,
                      cantidad: vm.miembros
                          .where((m) => m.estado == 'pendiente')
                          .length,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Metrica(
                      titulo: l10n.reunionesRegistradas,
                      cantidad: vm.reuniones.length,
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: t.fondo,
              child: TabBar(
                controller: _tabs,
                labelColor: t.acento,
                unselectedLabelColor: t.secundario,
                indicatorColor: t.acento,
                tabs: [
                  Tab(text: l10n.miembros),
                  Tab(text: l10n.asistenciaMinisterio),
                  Tab(text: l10n.eventosMinisterio),
                ],
              ),
            ),
            if (vm.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l10n.errorGuardarGestion,
                  style: t.errorTexto,
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _MiembrosTab(idMinisterio: widget.id),
                  _AsistenciaTab(idMinisterio: widget.id),
                  _EventosTab(idMinisterio: widget.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiembrosTab extends StatelessWidget {
  const _MiembrosTab({required this.idMinisterio});
  final String idMinisterio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<MinisterioGestionViewModel>();
    final pendientes = vm.miembros
        .where((m) => m.estado == 'pendiente')
        .toList();
    final activos = vm.miembros.where((m) => m.estado == 'activo').toList();
    return RefreshIndicator(
      onRefresh: () => vm.cargarMiembros(idMinisterio),
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.paddingPantalla),
        children: [
          Center(
            child: AppAgregar(
              tooltip: l10n.nuevoMiembroMinisterio,
              onPressed: () => _agregarMiembro(context, idMinisterio),
            ),
          ),
          const SizedBox(height: 20),
          _SeccionTitulo(
            texto: '${l10n.solicitudesPendientes} (${pendientes.length})',
          ),
          const SizedBox(height: 8),
          if (pendientes.isEmpty)
            _Vacio(texto: l10n.sinContenido)
          else
            for (final miembro in pendientes)
              _TarjetaMiembro(
                miembro: miembro,
                acciones: [
                  _AccionMiembro(
                    texto: l10n.aprobar,
                    icono: Icons.check_circle_outline,
                    onPressed: () => _actualizarMiembro(
                      context,
                      idMinisterio,
                      miembro,
                      'activo',
                    ),
                  ),
                  _AccionMiembro(
                    texto: l10n.rechazar,
                    icono: Icons.close,
                    onPressed: () => _actualizarMiembro(
                      context,
                      idMinisterio,
                      miembro,
                      'removido',
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 20),
          _SeccionTitulo(texto: '${l10n.miembrosActivos} (${activos.length})'),
          const SizedBox(height: 8),
          if (activos.isEmpty)
            _Vacio(texto: l10n.sinContenido)
          else
            for (final miembro in activos)
              _TarjetaMiembro(
                miembro: miembro,
                acciones: miembro.rol == 'lider'
                    ? const []
                    : [
                        IconButton(
                          tooltip: l10n.rechazar,
                          onPressed: () => _actualizarMiembro(
                            context,
                            idMinisterio,
                            miembro,
                            'removido',
                          ),
                          icon: Icon(
                            Icons.person_remove_outlined,
                            color: t.secundario,
                          ),
                        ),
                      ],
              ),
        ],
      ),
    );
  }

  Future<void> _agregarMiembro(BuildContext context, String id) async {
    final l10n = AppLocalizations.of(context);
    final datos =
        await showDialog<({String nombre, String apellido, String tipo})>(
          context: context,
          builder: (_) => _DialogoMiembro(),
        );
    if (datos == null || !context.mounted) return;
    try {
      await context.read<MinisterioGestionViewModel>().agregarMiembro(
        idMinisterio: id,
        nombre: datos.nombre,
        apellido: datos.apellido,
        tipo: datos.tipo,
      );
      if (context.mounted) _aviso(context, l10n.miembroAgregado);
    } catch (_) {
      if (context.mounted) _aviso(context, l10n.errorGuardarGestion);
    }
  }

  Future<void> _actualizarMiembro(
    BuildContext context,
    String id,
    MiembroMinisterio miembro,
    String estado,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.tokens.tarjetaFondo,
        content: Text(l10n.confirmarAccion, style: context.tokens.descripcion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(estado == 'activo' ? l10n.aprobar : l10n.rechazar),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    try {
      await context.read<MinisterioGestionViewModel>().actualizarEstado(
        idMinisterio: id,
        idMiembro: miembro.id,
        estado: estado,
      );
      if (context.mounted) {
        _aviso(
          context,
          estado == 'activo' ? l10n.solicitudAprobada : l10n.miembroRemovido,
        );
      }
    } catch (_) {
      if (context.mounted) _aviso(context, l10n.errorGuardarGestion);
    }
  }
}

class _DialogoMiembro extends StatefulWidget {
  @override
  State<_DialogoMiembro> createState() => _DialogoMiembroState();
}

class _DialogoMiembroState extends State<_DialogoMiembro> {
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  String _tipo = 'adulto';

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return AlertDialog(
      backgroundColor: t.tarjetaFondo,
      title: Text(l10n.nuevoMiembroMinisterio, style: t.subtitulo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            hint: l10n.nombre,
            controller: _nombre,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          AppTextField(
            hint: l10n.primerApellido,
            controller: _apellido,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          AppDropdownFormField<String>(
            initialValue: _tipo,
            decoration: InputDecoration(labelText: l10n.tipoMiembro),
            items: [
              DropdownMenuItem(value: 'adulto', child: Text(l10n.adulto)),
              DropdownMenuItem(value: 'menor', child: Text(l10n.menor)),
            ],
            onChanged: (value) => setState(() => _tipo = value ?? 'adulto'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelar),
        ),
        TextButton(
          onPressed:
              _nombre.text.trim().isEmpty || _apellido.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, (
                  nombre: _nombre.text.trim(),
                  apellido: _apellido.text.trim(),
                  tipo: _tipo,
                )),
          child: Text(l10n.guardar),
        ),
      ],
    );
  }
}

class _AsistenciaTab extends StatelessWidget {
  const _AsistenciaTab({required this.idMinisterio});
  final String idMinisterio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<MinisterioGestionViewModel>();
    return RefreshIndicator(
      onRefresh: () => vm.cargarReuniones(idMinisterio),
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.paddingPantalla),
        children: [
          AppButton(
            texto: l10n.nuevaReunion,
            onPressed: () => _editarAsistencia(context, idMinisterio),
          ),
          const SizedBox(height: 18),
          if (vm.reuniones.isEmpty)
            _Vacio(texto: l10n.sinReuniones)
          else
            for (final reunion in vm.reuniones)
              Card(
                color: t.campoFondo,
                child: ListTile(
                  title: Text(
                    reunion.registroCompleto
                        ? reunion.titulo
                        : '${reunion.titulo} · Registro incompleto',
                    style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${DateFormat('dd/MM/yyyy').format(reunion.fecha)} · ${l10n.presentes}: ${reunion.totalPresentes} · ${l10n.ausentes}: ${reunion.totalAusentes}',
                    style: t.cardDetalle,
                  ),
                  trailing: Icon(Icons.chevron_right, color: t.secundario),
                  onTap: () => _editarAsistencia(
                    context,
                    idMinisterio,
                    reunion: reunion,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

Future<void> _editarAsistencia(
  BuildContext context,
  String idMinisterio, {
  ReunionMinisterio? reunion,
}) async {
  final vm = context.read<MinisterioGestionViewModel>();
  final l10n = AppLocalizations.of(context);
  try {
    final members = vm.miembros.where((m) => m.estado == 'activo').toList();
    if (members.isEmpty) {
      _aviso(context, l10n.sinContenido);
      return;
    }
    final initial = reunion == null
        ? <String, AsistenciaMinisterio>{}
        : await vm.registros(idMinisterio: idMinisterio, idReunion: reunion.id);
    if (!context.mounted) return;
    final result =
        await showDialog<
          ({
            Map<String, bool> presentes,
            Map<String, String> justificaciones,
            String titulo,
            DateTime fecha,
          })
        >(
          context: context,
          builder: (_) => _DialogoAsistencia(
            miembros: members,
            inicial: initial,
            tituloInicial: reunion?.titulo ?? '',
            fechaInicial: reunion?.fecha,
          ),
        );
    if (result == null || !context.mounted) return;
    final records = members
        .map(
          (m) => AsistenciaMinisterio(
            idMiembro: m.id,
            nombre: m.nombreCompleto,
            presente: result.presentes[m.id] ?? false,
            justificacion: result.justificaciones[m.id] ?? '',
          ),
        )
        .toList();
    if (reunion == null) {
      await vm.crearReunion(
        idMinisterio: idMinisterio,
        titulo: result.titulo,
        fecha: result.fecha,
        asistencia: records,
      );
    } else {
      await vm.guardarAsistencia(
        idMinisterio: idMinisterio,
        idReunion: reunion.id,
        asistencia: records.where((r) {
          final previo = initial[r.idMiembro];
          return previo == null ||
              previo.presente != r.presente ||
              previo.justificacion != r.justificacion;
        }).toList(),
      );
    }
    if (context.mounted) {
      await vm.cargarReuniones(idMinisterio);
      if (context.mounted) _aviso(context, l10n.asistenciaGuardada);
    }
  } catch (_) {
    await vm.cargarReuniones(idMinisterio);
    if (context.mounted) {
      _aviso(
        context,
        'No se completó el guardado. Abre la reunión para revisar los registros y reintentar.',
      );
    }
  }
}

class _DialogoAsistencia extends StatefulWidget {
  const _DialogoAsistencia({
    required this.miembros,
    required this.inicial,
    required this.tituloInicial,
    this.fechaInicial,
  });
  final List<MiembroMinisterio> miembros;
  final Map<String, AsistenciaMinisterio> inicial;
  final String tituloInicial;
  final DateTime? fechaInicial;

  @override
  State<_DialogoAsistencia> createState() => _DialogoAsistenciaState();
}

class _DialogoAsistenciaState extends State<_DialogoAsistencia> {
  late final Map<String, bool> _presentes = {
    for (final miembro in widget.miembros)
      miembro.id: widget.inicial[miembro.id]?.presente ?? false,
  };
  late final Map<String, TextEditingController> _justificaciones = {
    for (final miembro in widget.miembros)
      miembro.id: TextEditingController(
        text: widget.inicial[miembro.id]?.justificacion ?? '',
      ),
  };
  late DateTime _fecha = widget.fechaInicial ?? DateTime.now();
  late final TextEditingController _titulo = TextEditingController(
    text: widget.tituloInicial,
  );

  @override
  void dispose() {
    _titulo.dispose();
    for (final controller in _justificaciones.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return AlertDialog(
      backgroundColor: t.tarjetaFondo,
      title: Text(
        widget.tituloInicial.isEmpty ? l10n.nuevaReunion : widget.tituloInicial,
        style: t.subtitulo,
      ),
      content: SizedBox(
        width: 460,
        height: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.tituloInicial.isEmpty)
              AppTextField(
                hint: l10n.tituloReunion,
                controller: _titulo,
                onChanged: (_) => setState(() {}),
              ),
            if (widget.tituloInicial.isEmpty)
              TextButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _fecha,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) setState(() => _fecha = date);
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  '${l10n.fechaEvento}: ${DateFormat('dd/MM/yyyy').format(_fecha)}',
                ),
              ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.miembros.length,
                itemBuilder: (_, i) {
                  final miembro = widget.miembros[i];
                  return Column(
                    children: [
                      CheckboxListTile(
                        value: _presentes[miembro.id],
                        activeColor: t.acento,
                        title: Text(miembro.nombreCompleto, style: t.campo),
                        subtitle: Text(
                          miembro.tipo == 'menor' ? l10n.menor : l10n.adulto,
                          style: t.cardDetalle,
                        ),
                        onChanged: (value) => setState(
                          () => _presentes[miembro.id] = value ?? false,
                        ),
                      ),
                      if (_presentes[miembro.id] != true)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: AppTextField(
                            hint: l10n.justificacion,
                            controller: _justificaciones[miembro.id],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelar),
        ),
        TextButton(
          onPressed: widget.tituloInicial.isEmpty && _titulo.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, (
                  presentes: Map<String, bool>.from(_presentes),
                  justificaciones: {
                    for (final entry in _justificaciones.entries)
                      entry.key: entry.value.text.trim(),
                  },
                  titulo: widget.tituloInicial.isEmpty
                      ? _titulo.text.trim()
                      : widget.tituloInicial,
                  fecha: _fecha,
                )),
          child: Text(l10n.guardarAsistencia),
        ),
      ],
    );
  }
}

class _EventosTab extends StatelessWidget {
  const _EventosTab({required this.idMinisterio});
  final String idMinisterio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<MinisterioGestionViewModel>();
    return RefreshIndicator(
      onRefresh: () => vm.cargarEventos(idMinisterio),
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.paddingPantalla),
        children: [
          AppButton(
            texto: l10n.nuevoEventoMinisterio,
            onPressed: () => _nuevoEvento(context, idMinisterio),
          ),
          const SizedBox(height: 18),
          if (vm.eventos.isEmpty)
            _Vacio(texto: l10n.sinEventosMinisterio)
          else
            for (final evento in vm.eventos)
              Card(
                color: t.campoFondo,
                child: ListTile(
                  title: Text(
                    evento.titulo,
                    style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${DateFormat('dd/MM/yyyy').format(evento.fecha)} · ${evento.horaInicio} - ${evento.horaFin}\n${evento.lugar}',
                    style: t.cardDetalle,
                  ),
                  isThreeLine: true,
                  trailing: evento.activo
                      ? IconButton(
                          tooltip: l10n.cancelarEvento,
                          onPressed: () =>
                              _cancelarEvento(context, idMinisterio, evento),
                          icon: Icon(
                            Icons.event_busy_outlined,
                            color: t.secundario,
                          ),
                        )
                      : Text(l10n.cancelar, style: t.lugar),
                ),
              ),
        ],
      ),
    );
  }
}

Future<void> _nuevoEvento(BuildContext context, String idMinisterio) async {
  final datos =
      await showDialog<
        ({
          String titulo,
          String texto,
          String lugar,
          DateTime fecha,
          String inicio,
          String fin,
          bool membresia,
        })
      >(context: context, builder: (_) => const _DialogoEvento());
  if (datos == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    await context.read<MinisterioGestionViewModel>().crearEvento(
      idMinisterio: idMinisterio,
      titulo: datos.titulo,
      texto: datos.texto,
      lugar: datos.lugar,
      fecha: datos.fecha,
      horaInicio: datos.inicio,
      horaFin: datos.fin,
      membresia: datos.membresia,
    );
    if (context.mounted) _aviso(context, l10n.eventoCreado);
  } catch (_) {
    if (context.mounted) _aviso(context, l10n.errorGuardarGestion);
  }
}

class _DialogoEvento extends StatefulWidget {
  const _DialogoEvento();
  @override
  State<_DialogoEvento> createState() => _DialogoEventoState();
}

class _DialogoEventoState extends State<_DialogoEvento> {
  final _titulo = TextEditingController();
  final _texto = TextEditingController();
  final _lugar = TextEditingController();
  DateTime _fecha = DateTime.now();
  TimeOfDay _inicio = const TimeOfDay(hour: 10, minute: 0);
  bool _membresia = false;
  TimeOfDay _fin = const TimeOfDay(hour: 11, minute: 0);

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
    _lugar.dispose();
    super.dispose();
  }

  String _hora(TimeOfDay value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    return AlertDialog(
      backgroundColor: t.tarjetaFondo,
      title: Text(l10n.nuevoEventoMinisterio, style: t.subtitulo),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              hint: l10n.titulo,
              controller: _titulo,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            AppTextField(hint: l10n.descripcion, controller: _texto),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.membresia),
              value: _membresia,
              onChanged: (v) => setState(() => _membresia = v),
            ),
            const SizedBox(height: 10),
            AppTextField(
              hint: l10n.lugar,
              controller: _lugar,
              onChanged: (_) => setState(() {}),
            ),
            TextButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _fecha,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 730)),
                );
                if (date != null) setState(() => _fecha = date);
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                '${l10n.fechaEvento}: ${DateFormat('dd/MM/yyyy').format(_fecha)}',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _inicio,
                      );
                      if (time != null) setState(() => _inicio = time);
                    },
                    child: Text('${l10n.horaInicio} ${_hora(_inicio)}'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _fin,
                      );
                      if (time != null) setState(() => _fin = time);
                    },
                    child: Text('${l10n.horaFin} ${_hora(_fin)}'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelar),
        ),
        TextButton(
          onPressed:
              _titulo.text.trim().isEmpty ||
                  _lugar.text.trim().isEmpty ||
                  _fin.hour * 60 + _fin.minute <=
                      _inicio.hour * 60 + _inicio.minute
              ? null
              : () => Navigator.pop(context, (
                  titulo: _titulo.text.trim(),
                  texto: _texto.text.trim(),
                  lugar: _lugar.text.trim(),
                  fecha: _fecha,
                  inicio: _hora(_inicio),
                  fin: _hora(_fin),
                  membresia: _membresia,
                )),
          child: Text(l10n.guardar),
        ),
      ],
    );
  }
}

Future<void> _cancelarEvento(
  BuildContext context,
  String idMinisterio,
  EventoMinisterio evento,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    await context.read<MinisterioGestionViewModel>().cancelarEvento(
      idMinisterio: idMinisterio,
      idEvento: evento.id,
    );
    if (context.mounted) _aviso(context, l10n.eventoCancelado);
  } catch (_) {
    if (context.mounted) _aviso(context, l10n.errorGuardarGestion);
  }
}

class _TarjetaMiembro extends StatelessWidget {
  const _TarjetaMiembro({required this.miembro, required this.acciones});
  final MiembroMinisterio miembro;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Card(
      color: t.campoFondo,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: t.tabNoSeleccionada,
          child: Icon(Icons.person_outline, color: t.secundario),
        ),
        title: Text(
          miembro.nombreCompleto,
          style: t.cardTitulo.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          miembro.tipo == 'menor' ? l10n.menor : l10n.adulto,
          style: t.cardDetalle,
        ),
        trailing: Wrap(spacing: 2, children: acciones),
      ),
    );
  }
}

class _AccionMiembro extends StatelessWidget {
  const _AccionMiembro({
    required this.texto,
    required this.icono,
    required this.onPressed,
  });
  final String texto;
  final IconData icono;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: Icon(icono, size: 18),
    label: Text(texto),
  );
}

class _SeccionTitulo extends StatelessWidget {
  const _SeccionTitulo({required this.texto});
  final String texto;
  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: context.tokens.subtitulo.copyWith(fontWeight: FontWeight.w700),
  );
}

class _Metrica extends StatelessWidget {
  const _Metrica({required this.titulo, required this.cantidad});
  final String titulo;
  final int cantidad;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: t.campoFondo,
        borderRadius: BorderRadius.circular(AppSizes.radio),
      ),
      child: Column(
        children: [
          Text(
            '$cantidad',
            style: t.subtitulo.copyWith(
              fontWeight: FontWeight.w700,
              color: t.acento,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            titulo,
            style: t.lugar,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.texto});
  final String texto;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Text(texto, style: context.tokens.descripcion),
  );
}

void _aviso(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(texto)));
