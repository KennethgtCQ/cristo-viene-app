import '../../../core/widgets/lista_paginada.dart';
import '../../../data/repositories/contenido_repository.dart' show Pagina;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/admin_registro.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/admin_view_model.dart';
import '../widgets/admin_dialog.dart';

typedef _EditarRegistroAdmin = Future<void> Function(AdminRegistro registro);

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        AdminViewModel(context.read<AdminRepository>())
          ..cargar(AdminSeccion.resumen),
    child: const _AdminPanelContenido(),
  );
}

class _AdminPanelContenido extends StatefulWidget {
  const _AdminPanelContenido();

  @override
  State<_AdminPanelContenido> createState() => _AdminPanelContenidoState();
}

class _AdminPanelContenidoState extends State<_AdminPanelContenido> {
  AdminSeccion _seccion = AdminSeccion.resumen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = context.watch<AdminViewModel>();
    final labels = _labels(l10n);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminPanel),
        leading: IconButton(
          tooltip: l10n.cancelar,
          onPressed: () => context.go('/inicio'),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: l10n.reintentar,
            onPressed: () => vm.cargar(_seccion),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 800;
          final sections = AdminSeccion.values;
          final selected = sections.indexOf(_seccion);
          return Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: selected,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (index) => _select(sections[index]),
                  destinations: [
                    for (final item in sections)
                      NavigationRailDestination(
                        icon: Icon(_icon(item)),
                        label: Text(labels[item]!),
                      ),
                  ],
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!wide)
                      SizedBox(
                        height: 62,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [
                            for (final item in sections)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ChoiceChip(
                                  label: Text(labels[item]!),
                                  selected: item == _seccion,
                                  onSelected: (_) => _select(item),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: vm.cargando
                          ? const Center(child: CircularProgressIndicator())
                          : vm.error != null
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(l10n.errorCargarGestion),
                                  const SizedBox(height: 8),
                                  FilledButton(
                                    onPressed: () => vm.cargar(_seccion),
                                    child: Text(l10n.reintentar),
                                  ),
                                ],
                              ),
                            )
                          : _contenido(context, vm, constraints.maxWidth),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _select(AdminSeccion seccion) {
    setState(() => _seccion = seccion);
    context.read<AdminViewModel>().cargar(seccion);
  }

  Widget _contenido(BuildContext context, AdminViewModel vm, double ancho) {
    final l10n = AppLocalizations.of(context);
    final p = const EdgeInsets.fromLTRB(20, 16, 20, 28);
    switch (_seccion) {
      case AdminSeccion.resumen:
        return ListView(
          padding: p,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metric(l10n.totalUsuarios, vm.totalUsuarios, Icons.people),
                _metric(
                  l10n.boletinEnRevision,
                  vm.publicacionesRevision.length,
                  Icons.rate_review,
                ),
                _metric(
                  l10n.eventosActivos,
                  vm.eventos.where((e) => e.booleano('activo', true)).length,
                  Icons.event,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.adminBoletin,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ...vm.publicacionesRevision.map(
              (post) => _publicationTile(context, vm, post),
            ),
            if (vm.publicacionesRevision.isEmpty) _empty(l10n.sinDatosAdmin),
          ],
        );
      case AdminSeccion.usuarios:
        return _paginada(
          context.read<AdminRepository>().paginaUsuarios,
          (u) => _userTile(context, vm, u),
          l10n.sinDatosAdmin,
          key: ValueKey(vm.revisionUsuarios),
        );
      case AdminSeccion.ministerios:
        return _records(
          context,
          vm.ministerios,
          l10n.crearMinisterio,
          () => _ministryDialog(context, vm),
          (m) => _ministryTile(context, vm, m),
        );
      case AdminSeccion.publicaciones:
        return _list(
          context,
          [...vm.publicacionesRevision, ...vm.publicacionesPublicadas],
          (p) => _publicationTile(
            context,
            vm,
            p,
            showArchive: p.texto('estado') == 'publicada',
          ),
        );
      case AdminSeccion.eventos:
        return _records(
          context,
          vm.eventos,
          l10n.crearEvento,
          () => _eventDialog(context, vm),
          (e) => _eventTile(context, vm, e),
        );
      case AdminSeccion.finanzas:
        return ListView(
          padding: p,
          children: [
            _recordsInline(
              context,
              l10n.iniciativas,
              vm.iniciativas,
              l10n.crearIniciativa,
              () => _editDialog(
                context,
                title: l10n.crearIniciativa,
                fields: const ['nombre', 'descripcion'],
                save: (v) => vm.guardarIniciativa(null, {
                  ...v,
                  'imagenUrl': '',
                  'icono': '',
                  'activo': true,
                  'orden': vm.iniciativas.length,
                  'metaMonto': null,
                  'montoRecaudado': 0,
                }),
              ),
              (row) => _editDialog(
                context,
                title: l10n.editarIniciativa,
                fields: const ['nombre', 'descripcion'],
                initial: row.datos,
                save: (v) => vm.guardarIniciativa(row.id, v),
              ),
            ),
            _recordsInline(
              context,
              l10n.bancos,
              vm.bancos,
              l10n.crearBanco,
              () => _bankDialog(context, vm),
              (row) => _bankDialog(context, vm, row),
            ),
            const SizedBox(height: 20),
            Text(l10n.ofrendas, style: Theme.of(context).textTheme.titleLarge),
            ListaPaginada<AdminRegistro>(
              primera: context.read<AdminRepository>().paginaOfrendas,
              id: (o) => o.id,
              builder: (context, ofrendas, pie) => Column(
                children: [
                  if (ofrendas.isEmpty) _empty(l10n.sinDatosAdmin),
                  ...ofrendas.map(
                    (o) => ListTile(
                      title: Text(
                        '${o.texto('moneda')} ${o.datos['monto'] ?? ''}',
                      ),
                      subtitle: Text(o.texto('estado', 'Registro anterior')),
                      trailing: o.texto('estado') == 'pendiente'
                          ? TextButton(
                              onPressed: vm.guardando
                                  ? null
                                  : () async {
                                      final confirmado = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text(
                                            '¿Verificaste el depósito?',
                                          ),
                                          content: Text(
                                            'Confirma únicamente si verificaste el ingreso de ₡${o.datos['monto']} del usuario ${o.texto('idUsuario')}, banco ${o.texto('idBanco')}, operación ${o.id}.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                              child: const Text('Cancelar'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, true),
                                              child: const Text('Confirmar'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmado != true) return;
                                      try {
                                        await vm.confirmarOfrenda(o.id);
                                        await vm.cargar(AdminSeccion.finanzas);
                                      } catch (_) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'No se pudo confirmar la ofrenda.',
                                                  ),
                                                ),
                                              );
                                        }
                                      }
                                    },
                              child: const Text('Conciliar'),
                            )
                          : null,
                    ),
                  ),
                  pie,
                ],
              ),
            ),
          ],
        );
      case AdminSeccion.categorias:
        return _records(
          context,
          vm.categorias,
          l10n.crearCategoria,
          () => _categoryDialog(context, vm),
          (c) => _simpleTile(
            c,
            c.texto('nombre'),
            c.texto('tipo'),
            trailing: IconButton(
              tooltip: l10n.editarPerfil,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _categoryDialog(context, vm, c),
            ),
          ),
        );
      case AdminSeccion.auditoria:
        return _paginada(
          context.read<AdminRepository>().paginaLogs,
          (log) =>
              _simpleTile(log, log.texto('accion'), log.texto('coleccion')),
          l10n.sinLogsAdmin,
        );
      case AdminSeccion.legal:
        return ListView(
          padding: p,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l10n.legalHostingPendiente),
              ),
            ),
          ],
        );
    }
  }

  Widget _paginada(
    Future<Pagina<AdminRegistro>> Function() primera,
    Widget Function(AdminRegistro) tile,
    String vacio, {
    Key? key,
  }) => ListaPaginada<AdminRegistro>(
    key: key,
    primera: primera,
    id: (r) => r.id,
    builder: (context, items, pie) => ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [if (items.isEmpty) _empty(vacio), ...items.map(tile), pie],
    ),
  );

  Widget _list(
    BuildContext context,
    List<AdminRegistro> rows,
    Widget Function(AdminRegistro) tile, {
    String? empty,
  }) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: rows.isEmpty
        ? [_empty(empty ?? AppLocalizations.of(context).sinDatosAdmin)]
        : rows.map(tile).toList(),
  );

  Widget _records(
    BuildContext context,
    List<AdminRegistro> rows,
    String action,
    VoidCallback onAdd,
    Widget Function(AdminRegistro) tile,
  ) => Column(
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(action),
          ),
        ),
      ),
      Expanded(child: _list(context, rows, tile)),
    ],
  );

  Widget _recordsInline(
    BuildContext context,
    String title,
    List<AdminRegistro> rows,
    String action,
    VoidCallback onAdd,
    _EditarRegistroAdmin? onEdit,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(action),
          ),
        ],
      ),
      ...rows.map(
        (row) => _simpleTile(
          row,
          row.texto('nombre'),
          row.texto('descripcion'),
          trailing: onEdit == null
              ? null
              : IconButton(
                  tooltip: AppLocalizations.of(context).editarPerfil,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => onEdit(row),
                ),
        ),
      ),
      if (rows.isEmpty) _empty(AppLocalizations.of(context).sinDatosAdmin),
      const SizedBox(height: 24),
    ],
  );

  Widget _metric(String label, int value, IconData icon) => SizedBox(
    width: 230,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(label),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _empty(String label) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(child: Text(label)),
  );

  Widget _simpleTile(
    AdminRegistro row,
    String title,
    String subtitle, {
    Widget? trailing,
  }) => Card(
    child: ListTile(
      title: Text(title.isEmpty ? row.id : title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: trailing ?? Text(row.texto('estado')),
    ),
  );

  Widget _userTile(
    BuildContext context,
    AdminViewModel vm,
    AdminRegistro user,
  ) {
    final l10n = AppLocalizations.of(context);
    final name = '${user.texto('nombre')} ${user.texto('primerApellido')}'
        .trim();
    final role = user.texto('idRol', 'usuario');
    final uidActual = context.read<AuthViewModel>().usuario?.idUsuario;
    return Card(
      child: ListTile(
        title: Text(name.isEmpty ? user.texto('correo', user.id) : name),
        subtitle: Text('${user.texto('correoElectronico')} · $role'),
        trailing: user.id == uidActual
            ? Chip(label: Text(_roleLabel(l10n, role)))
            : PopupMenuButton<String>(
                tooltip: l10n.editarPerfil,
                onSelected: (value) {
                  if (value == 'toggle') {
                    vm.actualizarUsuario(
                      user.id,
                      role,
                      !user.booleano('activo', true),
                    );
                  } else {
                    vm.actualizarUsuario(
                      user.id,
                      value,
                      user.booleano('activo', true),
                    );
                  }
                },
                itemBuilder: (_) => [
                  for (final item in const [
                    'usuario',
                    'lider',
                    'editor',
                    'admin',
                  ])
                    PopupMenuItem(
                      value: item,
                      child: Text(_roleLabel(l10n, item)),
                    ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      user.booleano('activo', true)
                          ? l10n.desactivar
                          : l10n.activo,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _ministryTile(
    BuildContext context,
    AdminViewModel vm,
    AdminRegistro ministry,
  ) => Card(
    child: ListTile(
      title: Text(ministry.texto('nombre', ministry.id)),
      subtitle: Text(ministry.texto('descripcion')),
      trailing: Wrap(
        children: [
          IconButton(
            tooltip: AppLocalizations.of(context).editarPerfil,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _ministryDialog(context, vm, ministry),
          ),
          if (ministry.booleano('activo', true))
            IconButton(
              tooltip: AppLocalizations.of(context).desactivar,
              icon: const Icon(Icons.pause_circle_outline),
              onPressed: () => vm.desactivarMinisterio(ministry.id),
            )
          else
            Text(AppLocalizations.of(context).desactivado),
        ],
      ),
    ),
  );

  Widget _eventTile(
    BuildContext context,
    AdminViewModel vm,
    AdminRegistro event,
  ) => Card(
    child: ListTile(
      title: Text(event.texto('titulo', event.id)),
      subtitle: Text(
        '${event.texto('lugar')} · ${_formatDate(event.datos['fecha'])}',
      ),
      trailing: event.booleano('activo', true)
          ? Wrap(
              children: [
                IconButton(
                  tooltip: AppLocalizations.of(context).editarEvento,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _eventDialog(context, vm, event),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).desactivar,
                  icon: const Icon(Icons.event_busy),
                  onPressed: () => vm.cancelarEvento(event.id),
                ),
              ],
            )
          : Text(AppLocalizations.of(context).desactivado),
    ),
  );

  Widget _publicationTile(
    BuildContext context,
    AdminViewModel vm,
    AdminRegistro post, {
    bool showArchive = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final inReview = post.texto('estado') == 'enRevision';
    return Card(
      child: ListTile(
        title: Text(post.texto('titulo', post.id)),
        subtitle: Text('${post.texto('categoria')} · ${post.texto('estado')}'),
        isThreeLine: post.texto('texto').isNotEmpty,
        trailing: Wrap(
          spacing: 0,
          children: [
            if (inReview)
              IconButton(
                tooltip: l10n.aprobarPublicacion,
                icon: const Icon(Icons.check_circle_outline),
                onPressed: () => vm.resolverPublicacion(post.id, aprobar: true),
              ),
            if (inReview)
              IconButton(
                tooltip: l10n.rechazarPublicacion,
                icon: const Icon(Icons.undo),
                onPressed: () =>
                    vm.resolverPublicacion(post.id, aprobar: false),
              ),
            if (showArchive)
              IconButton(
                tooltip: l10n.archivarPublicacion,
                icon: const Icon(Icons.archive_outlined),
                onPressed: () => vm.archivarPublicacion(post.id),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _ministryDialog(
    BuildContext context,
    AdminViewModel vm, [
    AdminRegistro? ministry,
  ]) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: ministry?.texto('nombre') ?? '');
    final description = TextEditingController(
      text: ministry?.texto('descripcion') ?? '',
    );
    final leaders = vm.usuarios
        .where((u) => u.texto('idRol') == 'lider')
        .toList();
    final oldLeaderId = ministry?.texto('idLider');
    String? leaderId = oldLeaderId != null && oldLeaderId.isNotEmpty
        ? oldLeaderId
        : null;
    final existingLeaderMissing =
        leaderId != null && !leaders.any((leader) => leader.id == leaderId);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AdminDialog(
          title: ministry == null
              ? l10n.crearMinisterio
              : l10n.editarMinisterio,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: name,
                hint: l10n.nombre,
                mostrarEtiqueta: true,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: description,
                hint: l10n.descripcion,
                mostrarEtiqueta: true,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: leaderId,
                decoration: InputDecoration(labelText: l10n.asignarLider),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.sinLider),
                  ),
                  if (existingLeaderMissing)
                    DropdownMenuItem<String?>(
                      value: leaderId,
                      child: Text(leaderId!),
                    ),
                  for (final leader in leaders)
                    DropdownMenuItem<String?>(
                      value: leader.id,
                      child: Text(
                        '${leader.texto('nombre')} ${leader.texto('primerApellido')}'
                            .trim(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setDialogState(() => leaderId = value),
              ),
            ],
          ),
          onSave: () => Navigator.pop(dialogContext, {
            'nombre': name.text.trim(),
            'descripcion': description.text.trim(),
            'idLider': leaderId,
          }),
        ),
      ),
    );
    if (result != null &&
        context.mounted &&
        (result['nombre'] as String).isNotEmpty) {
      try {
        await vm.guardarMinisterio(ministry?.id, {
          ...result,
          if (ministry == null) ...{
            'logo': '',
            'imagenFondo': '',
            'horario': '',
            'lugar': '',
            'detalle': '',
            'rangoEdad': {'edadMinima': 0, 'edadMaxima': 120},
            'idCategoria': '',
            'activo': true,
            'publico': true,
          },
        });
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
        }
      }
    }
    name.dispose();
    description.dispose();
  }

  Future<void> _categoryDialog(
    BuildContext context,
    AdminViewModel vm, [
    AdminRegistro? category,
  ]) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: category?.texto('nombre') ?? '');
    final allowed = const ['ministerio', 'boletin', 'oracion'];
    String type = allowed.contains(category?.texto('tipo'))
        ? category!.texto('tipo')
        : 'boletin';
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AdminDialog(
          title: category == null ? l10n.crearCategoria : l10n.editarCategoria,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: name,
                hint: l10n.nombre,
                mostrarEtiqueta: true,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: type,
                decoration: InputDecoration(labelText: l10n.tipoCategoria),
                items: [
                  DropdownMenuItem(
                    value: 'ministerio',
                    child: Text(l10n.adminMinisterios),
                  ),
                  DropdownMenuItem(
                    value: 'boletin',
                    child: Text(l10n.adminBoletin),
                  ),
                  DropdownMenuItem(
                    value: 'oracion',
                    child: Text(l10n.misPeticionesOracion),
                  ),
                ],
                onChanged: (value) =>
                    setDialogState(() => type = value ?? 'boletin'),
              ),
            ],
          ),
          onSave: () => Navigator.pop(dialogContext, {
            'nombre': name.text.trim(),
            'tipo': type,
          }),
        ),
      ),
    );
    if (values != null && values['nombre']!.isNotEmpty && context.mounted) {
      try {
        await vm.guardarCategoria(category?.id, {
          ...values,
          if (category == null) 'activo': true,
        });
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
        }
      }
    }
    name.dispose();
  }

  Future<void> _bankDialog(
    BuildContext context,
    AdminViewModel vm, [
    AdminRegistro? bank,
  ]) async {
    final accountList = bank?.datos['cuentas'];
    final accounts = accountList is List
        ? accountList
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
        : <Map<String, dynamic>>[];
    final first = accounts.isEmpty ? <String, dynamic>{} : accounts.first;
    await _editDialog(
      context,
      title: bank == null
          ? AppLocalizations.of(context).crearBanco
          : AppLocalizations.of(context).editarBanco,
      fields: const [
        'nombre',
        'nombreCorto',
        'numeroSinpe',
        'moneda',
        'numeroCuenta',
        'cuentaCliente',
        'iban',
      ],
      initial: {
        ...?bank?.datos,
        'moneda': first['moneda'] ?? 'CRC',
        'numeroCuenta': first['numeroCuenta'] ?? '',
        'cuentaCliente': first['cuentaCliente'] ?? '',
        'iban': first['iban'] ?? '',
      },
      save: (values) {
        final rest = accounts.length > 1
            ? accounts.skip(1).toList()
            : <Map<String, dynamic>>[];
        final fields = Map<String, dynamic>.from(values);
        final currency = fields.remove('moneda');
        final accountNumber = fields.remove('numeroCuenta');
        final customerAccount = fields.remove('cuentaCliente');
        final iban = fields.remove('iban');
        final data = <String, dynamic>{
          ...fields,
          'logoUrl': bank?.texto('logoUrl') ?? '',
          'colorPrimario': bank?.texto('colorPrimario') ?? '#D8B24B',
          'activo': bank?.booleano('activo', true) ?? true,
          'orden': bank?.entero('orden', vm.bancos.length) ?? vm.bancos.length,
          'cuentas': [
            {
              'moneda': currency,
              'numeroCuenta': accountNumber,
              'cuentaCliente': customerAccount,
              'iban': iban,
            },
            ...rest,
          ],
        };
        return vm.guardarBanco(bank?.id, data);
      },
    );
  }

  Future<void> _editDialog(
    BuildContext context, {
    required String title,
    required List<String> fields,
    Map<String, dynamic> initial = const {},
    required Future<void> Function(Map<String, dynamic>) save,
  }) async {
    final controllers = {
      for (final field in fields)
        field: TextEditingController(
          text: initial[field] is String ? initial[field] as String : '',
        ),
    };
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AdminDialog(
        title: title,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final field in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppTextField(
                  controller: controllers[field],
                  hint: _fieldLabel(l10n, field),
                  mostrarEtiqueta: true,
                ),
              ),
          ],
        ),
        onCancel: () => Navigator.pop(dialogContext, false),
        onSave: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (result == true && context.mounted) {
      if (controllers['nombre']?.text.trim().isEmpty == true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
      } else {
        try {
          await save({
            for (final entry in controllers.entries)
              entry.key: entry.value.text.trim(),
          });
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
          }
        }
      }
    }
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> _eventDialog(
    BuildContext context,
    AdminViewModel vm, [
    AdminRegistro? event,
  ]) async {
    final l10n = AppLocalizations.of(context);
    final title = TextEditingController(text: event?.texto('titulo') ?? '');
    final details = TextEditingController(text: event?.texto('texto') ?? '');
    final place = TextEditingController(text: event?.texto('lugar') ?? '');
    final image = TextEditingController(
      text: event?.texto('imagenPortada') ?? '',
    );
    void liberarControles() {
      title.dispose();
      details.dispose();
      place.dispose();
      image.dispose();
    }

    DateTime date =
        _dateValue(event?.datos['fecha']) ??
        DateTime.now().add(const Duration(days: 1));
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: event == null ? DateTime.now() : DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (selectedDate == null || !context.mounted) {
      liberarControles();
      return;
    }
    date = selectedDate;
    final horaInicioExistente = _horaEvento(event?.texto('horaInicio'), 10);
    final horaFinExistente = _horaEvento(event?.texto('horaFin'), 11);
    final horaInicio = await showTimePicker(
      context: context,
      initialTime: horaInicioExistente,
    );
    if (horaInicio == null || !context.mounted) {
      liberarControles();
      return;
    }
    final horaFin = await showTimePicker(
      context: context,
      initialTime: horaFinExistente,
    );
    if (horaFin == null || !context.mounted) {
      liberarControles();
      return;
    }
    final horarioValido =
        horaFin.hour * 60 + horaFin.minute >
        horaInicio.hour * 60 + horaInicio.minute;
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AdminDialog(
        title: event == null ? l10n.crearEvento : l10n.editarEvento,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: title,
              hint: l10n.titulo,
              mostrarEtiqueta: true,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: details,
              hint: l10n.descripcion,
              mostrarEtiqueta: true,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: place,
              hint: l10n.lugar,
              mostrarEtiqueta: true,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: image,
              hint: l10n.imagenPortadaUrl,
              mostrarEtiqueta: true,
            ),
            const SizedBox(height: 12),
            Text(
              '${_formatDate(date)} · ${_formatoHora(horaInicio)} - ${_formatoHora(horaFin)}',
            ),
            if (!horarioValido)
              Text(
                l10n.horaFinDespuesInicio,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
        onSave: horarioValido
            ? () => Navigator.pop(dialogContext, [
                title.text.trim(),
                details.text.trim(),
                place.text.trim(),
                image.text.trim(),
                _formatoHora(horaInicio),
                _formatoHora(horaFin),
              ])
            : null,
      ),
    );
    if (values != null && context.mounted && values.first.isNotEmpty) {
      try {
        await vm.guardarEvento(event?.id, {
          'titulo': values[0],
          'texto': values[1],
          'lugar': values[2],
          'fecha': date,
          'horaInicio': values[4],
          'horaFin': values[5],
          'imagenPortada': values[3],
          'activo': true,
          'idMinisterio': event?.datos['idMinisterio'],
          'idCategoria': event?.datos['idCategoria'],
          'idAutor': event?.texto('idAutor'),
          'contadorAsistentes': event?.entero('contadorAsistentes') ?? 0,
        });
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
        }
      }
    }
    liberarControles();
  }

  static TimeOfDay _horaEvento(String? valor, int horaPredeterminada) {
    final partes = valor?.split(':') ?? const [];
    final hora = partes.isNotEmpty ? int.tryParse(partes[0]) : null;
    final minuto = partes.length > 1 ? int.tryParse(partes[1]) : null;
    if (hora == null || minuto == null || hora > 23 || minuto > 59) {
      return TimeOfDay(hour: horaPredeterminada, minute: 0);
    }
    return TimeOfDay(hour: hora, minute: minuto);
  }

  static String _formatoHora(TimeOfDay hora) =>
      '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}';

  static String _formatDate(Object? value) {
    final date = _dateValue(value);
    return date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static DateTime? _dateValue(Object? value) {
    if (value is DateTime) return value;
    try {
      final converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      // Un registro antiguo sin fecha válida no permite precargar el selector.
    }
    return null;
  }

  static IconData _icon(AdminSeccion value) => switch (value) {
    AdminSeccion.resumen => Icons.dashboard_outlined,
    AdminSeccion.usuarios => Icons.people_outline,
    AdminSeccion.ministerios => Icons.groups_outlined,
    AdminSeccion.publicaciones => Icons.article_outlined,
    AdminSeccion.eventos => Icons.event_outlined,
    AdminSeccion.finanzas => Icons.volunteer_activism_outlined,
    AdminSeccion.categorias => Icons.category_outlined,
    AdminSeccion.auditoria => Icons.manage_search_outlined,
    AdminSeccion.legal => Icons.policy_outlined,
  };

  static Map<AdminSeccion, String> _labels(AppLocalizations l10n) => {
    AdminSeccion.resumen: l10n.adminResumen,
    AdminSeccion.usuarios: l10n.adminUsuarios,
    AdminSeccion.ministerios: l10n.adminMinisterios,
    AdminSeccion.publicaciones: l10n.adminBoletin,
    AdminSeccion.eventos: l10n.adminEventos,
    AdminSeccion.finanzas: l10n.adminFinanzas,
    AdminSeccion.categorias: l10n.adminCategorias,
    AdminSeccion.auditoria: l10n.adminAuditoria,
    AdminSeccion.legal: l10n.adminLegal,
  };

  static String _roleLabel(AppLocalizations l10n, String role) =>
      switch (role) {
        'lider' => l10n.rolLider,
        'editor' => l10n.rolEditor,
        'admin' => l10n.rolAdmin,
        _ => l10n.rolUsuario,
      };

  static String _fieldLabel(AppLocalizations l10n, String field) =>
      switch (field) {
        'nombre' => l10n.nombre,
        'descripcion' => l10n.descripcion,
        'tipo' => l10n.tipoCategoria,
        'numeroCuenta' => l10n.numeroCuenta,
        'nombreCorto' => l10n.nombreCorto,
        'numeroSinpe' => l10n.numeroSinpe,
        'cuentaCliente' => l10n.cuentaCliente,
        'iban' => l10n.iban,
        'moneda' => l10n.moneda,
        _ => field,
      };
}
