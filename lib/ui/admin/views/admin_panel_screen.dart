import '../../../core/widgets/app_dropdown.dart';
import '../../../core/widgets/app_carga.dart';
import 'dart:typed_data';

import '../../../data/services/imagen_subida_service.dart';
import '../../../core/widgets/app_agregar.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../auth/widgets/confirmar_cierre_sesion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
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
import 'autorizaciones_parentales_panel.dart';
import 'miembros_panel.dart';

typedef _EditarRegistroAdmin = Future<void> Function(AdminRegistro registro);

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        AdminViewModel(context.read<AdminRepository>())
          ..cargar(AdminSeccion.resumen),
    child: Theme(
      data: AppTheme.oscuro(_gold),
      child: const _AdminPanelContenido(),
    ),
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
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final user = context.watch<AuthViewModel>().usuario;
    final name = user?.nombreCompleto.trim() ?? '';
    final initial = name.isEmpty ? 'A' : name.characters.first.toUpperCase();
    final avatar = CircleAvatar(
      radius: 20,
      backgroundColor: _raised,
      child: Text(initial, style: _bold(16, _gold)),
    );
    Widget nav(BuildContext navContext) => Material(
      color: _surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppLogo(sobreFondoOscuro: true),
                      ),
                    ),
                  ),
                  if (!wide)
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(navContext),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    for (final section in AdminSeccion.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ListTile(
                          minTileHeight: wide ? 44 : 52,
                          dense: true,
                          horizontalTitleGap: 12,
                          minLeadingWidth: 6,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          selected: section == _seccion,
                          selectedColor: _gold,
                          textColor: _muted,
                          selectedTileColor: _raised,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          leading: CircleAvatar(
                            radius: 3,
                            backgroundColor: section == _seccion
                                ? _gold
                                : _muted,
                          ),
                          title: Text(
                            labels[section]!,
                            style: TextStyle(fontSize: wide ? 14 : 16),
                          ),
                          onTap: () {
                            if (!wide) Navigator.pop(navContext);
                            _select(section);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (!wide)
                Row(
                  children: [
                    avatar,
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: _bold(16)),
                          Text(l10n.rolAdmin, style: _detail),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => confirmarCierreSesion(context),
                      child: Text(l10n.panelSalir),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    final account = PopupMenuButton<String>(
      tooltip: l10n.panelCuenta,
      onSelected: (value) {
        if (value == 'exit') {
          confirmarCierreSesion(context);
        } else if (value == 'home') {
          context.go('/inicio');
        } else {
          vm.cargar(_seccion);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'home', child: Text(l10n.navInicio)),
        PopupMenuItem(value: 'refresh', child: Text(l10n.reintentar)),
        PopupMenuItem(value: 'exit', child: Text(l10n.panelSalir)),
      ],
      child: avatar,
    );
    return Scaffold(
      backgroundColor: _background,
      drawer: wide
          ? null
          : Drawer(
              width: MediaQuery.sizeOf(context).width,
              shape: const RoundedRectangleBorder(),
              child: Builder(builder: nav),
            ),
      body: Row(
        children: [
          if (wide) SizedBox(width: 232, child: nav(context)),
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 40 : 20,
                  wide ? 32 : 16,
                  wide ? 40 : 20,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!wide)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Row(
                          children: [
                            Builder(
                              builder: (ctx) => IconButton.filledTonal(
                                tooltip: MaterialLocalizations.of(ctx)
                                    .openAppDrawerTooltip,
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                                icon: const Icon(Icons.menu),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppLogo(sobreFondoOscuro: true),
                              ),
                            ),
                            account,
                          ],
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.adminPanel.toUpperCase(),
                                style: _label,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                labels[_seccion]!,
                                style: _bold(wide ? 34 : 30),
                              ),
                            ],
                          ),
                        ),
                        if (wide) account,
                      ],
                    ),
                    SizedBox(height: wide ? 28 : 20),
                    Expanded(
                      child: vm.cargando
                          ? const Center(child: AppCarga())
                          : vm.error != null
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(l10n.errorCargarGestion),
                                  TextButton(
                                    onPressed: () => vm.cargar(_seccion),
                                    child: Text(l10n.reintentar),
                                  ),
                                ],
                              ),
                            )
                          : LayoutBuilder(
                              builder: (_, bounds) =>
                                  _contenido(context, vm, bounds.maxWidth),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
        return _summary(context, vm, ancho);
      case AdminSeccion.miembros:
        return const MiembrosPanel();
      case AdminSeccion.usuarios:
        return ListaPaginada<AdminRegistro>(
          key: ValueKey(vm.revisionUsuarios),
          primera: context.read<AdminRepository>().paginaUsuarios,
          id: (u) => u.id,
          builder: (ctx, users, foot) => ListView(
            children: [
              _panel([
                if (ancho >= 600)
                  Row(
                    children: [
                      const SizedBox(width: 52),
                      Expanded(
                        flex: 3,
                        child: Text(
                          l10n.panelCuenta.toUpperCase(),
                          style: _label,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(l10n.panelRol.toUpperCase(), style: _label),
                      ),
                      Text(l10n.panelActiva.toUpperCase(), style: _label),
                    ],
                  ),
                if (users.isEmpty) _empty(l10n.sinDatosAdmin),
                for (final u in users) ...[
                  if (ancho >= 600 || u != users.first)
                    const Divider(color: _raised, height: 1),
                  _userTile(context, vm, u),
                ],
              ]),
              foot,
            ],
          ),
        );
      case AdminSeccion.autorizaciones:
        return const AutorizacionesParentalesPanel();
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
          child: AppAgregar(tooltip: action, onPressed: onAdd),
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
          AppAgregar(tooltip: action, onPressed: onAdd),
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

  Widget _panel(List<Widget> children) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _summary(BuildContext context, AdminViewModel vm, double width) {
    final l = AppLocalizations.of(context);
    final mobile = MediaQuery.sizeOf(context).width < 800;
    final events = vm.eventos.where((e) => e.booleano('activo', true)).toList();
    Widget metric(
      String label,
      int n, {
      bool accent = false,
      bool horizontal = false,
    }) {
      final caption = Text(label.toUpperCase(), style: _label);
      final value = Text(
        '$n',
        style: _bold(mobile ? 32 : 40, accent ? _gold : Colors.white),
      );
      return _panel(
        horizontal
            ? [
                Row(
                  children: [
                    Expanded(child: caption),
                    value,
                  ],
                ),
              ]
            : [caption, const SizedBox(height: 8), value],
      );
    }

    final users = metric(l.adminUsuarios, vm.totalUsuarios, horizontal: mobile);
    final review = metric(
      mobile ? l.estadoEnRevision : l.panelRevision,
      vm.publicacionesRevision.length,
      accent: true,
    );
    final active = metric(l.eventosActivos, events.length);
    Widget group(String title, List<Widget> rows) => _panel([
      Text(title, style: _bold(mobile ? 18 : 20)),
      if (rows.isEmpty) _empty(l.sinDatosAdmin),
      for (final row in rows) ...[
        const Divider(height: 16, color: _raised),
        row,
      ],
    ]);
    final posts = group(l.panelRevision, [
      for (final post in vm.publicacionesRevision)
        Builder(
          builder: (ctx) {
            final author = post.texto('autorNombre');
            final info = _recordText(
              post.texto('titulo', post.id),
              [
                post.texto('categoria'),
                if (author.isNotEmpty) l.panelAutor(author),
              ].where((s) => s.isNotEmpty).join(' · '),
            );
            final approve = FilledButton(
              onPressed: vm.guardando
                  ? null
                  : () => vm.resolverPublicacion(post.id, aprobar: true),
              child: Text(l.aprobar),
            );
            final reject = FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _raised,
                foregroundColor: Colors.white,
              ),
              onPressed: vm.guardando
                  ? null
                  : () => _rechazarPublicacion(ctx, vm, post),
              child: Text(l.rechazar),
            );
            return (width >= 740 ? (width - 20) * 0.6 - 40 : width - 40) < 410
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      info,
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: approve),
                          const SizedBox(width: 10),
                          Expanded(child: reject),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: info),
                      approve,
                      const SizedBox(width: 10),
                      reject,
                    ],
                  );
          },
        ),
    ]);
    final list = group(l.eventosActivos, [
      for (final e in events)
        Row(
          children: [
            Expanded(
              child: _recordText(
                e.texto('titulo', e.id),
                [
                  e.texto('lugar'),
                  _formatDate(e.datos['fecha']),
                  e.texto('horaInicio'),
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
            _badge(l.activo),
          ],
        ),
    ]);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (mobile) ...[users, const SizedBox(height: 12)],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mobile) ...[Expanded(child: users), const SizedBox(width: 20)],
            Expanded(child: review),
            SizedBox(width: mobile ? 12 : 20),
            Expanded(child: active),
          ],
        ),
        SizedBox(height: mobile ? 20 : 28),
        if (width >= 740)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: posts),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: list),
              ],
            ),
          )
        else ...[
          posts,
          const SizedBox(height: 20),
          list,
        ],
      ],
    );
  }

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
    final self = user.id == uidActual;
    final email = user.texto('correoElectronico', user.texto('correo'));
    final title = name.isEmpty
        ? user.texto('correoElectronico', user.id)
        : name;
    final active = user.booleano('activo', true);
    final estadoRegistro = user.texto('estadoRegistro');
    final enabled = !self && !vm.guardando &&
        const {'', 'adulto', 'aprobado'}.contains(estadoRegistro);
    final account = Row(
      children: [
        CircleAvatar(
          backgroundColor: _raised,
          child: Text(
            title.characters.isEmpty
                ? '?'
                : title.characters.first.toUpperCase(),
            style: _bold(16, _gold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  Text(title, style: _bold(16)),
                  if (self) _badge(l10n.panelTu),
                ],
              ),
              Text(email, style: _detail),
            ],
          ),
        ),
      ],
    );
    final roleControl = self
        ? Text(_roleLabel(l10n, role))
        : AppDropdown<String>(
            value: role,
            onChanged: enabled ? (value) {
              if (value != null) vm.actualizarUsuario(user.id, value, active);
            } : null,
            items: [
              for (final r in ['usuario', 'lider', 'editor', 'admin'])
                DropdownMenuItem(value: r, child: Text(_roleLabel(l10n, r))),
            ],
            trigger: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_roleLabel(l10n, role)),
                  const Icon(Icons.expand_more, size: 16),
                ],
              ),
            ),
          );
    final toggle = Switch(
      value: active,
      onChanged: enabled
          ? (value) => vm.actualizarUsuario(user.id, role, value)
          : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(
        builder: (_, box) => box.maxWidth < 550
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  account,
                  Row(children: [roleControl, const Spacer(), toggle]),
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 3, child: account),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: roleControl,
                    ),
                  ),
                  toggle,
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
      subtitle: Text([
        vm.categoriasMinisterios[ministry.texto('idCategoria')] ??
            AppLocalizations.of(context).sinCategoria,
        if (ministry.texto('descripcion').isNotEmpty) ministry.texto('descripcion'),
      ].join(' · ')),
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
                onPressed: vm.guardando
                    ? null
                    : () => _rechazarPublicacion(context, vm, post),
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

  Future<void> _rechazarPublicacion(
    BuildContext context,
    AdminViewModel vm,
    AdminRegistro post,
  ) async {
    final l = AppLocalizations.of(context);
    final formulario = GlobalKey<FormState>();
    var motivo = '';
    final respuesta = await showDialog<String>(
      context: context,
      builder: (dialogo) => AlertDialog(
        scrollable: true,
        title: Text(l.motivoRechazo),
        content: Form(
          key: formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(post.texto('titulo')),
              const SizedBox(height: 16),
              TextFormField(
                autofocus: true,
                minLines: 3,
                maxLines: 6,
                maxLength: 1000,
                decoration: InputDecoration(
                  hintText: Localizations.localeOf(context).languageCode == 'en'
                      ? 'Tell the editor what to change. This message will be emailed.'
                      : 'Indica al editor qué debe cambiar. Recibirá este mensaje por correo.',
                  hintMaxLines: 4,
                ),
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? l.errCampoRequerido
                    : null,
                onChanged: (v) => motivo = v.trim(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: Text(l.cancelar),
          ),
          FilledButton(
            onPressed: () {
              if (formulario.currentState!.validate()) {
                Navigator.pop(dialogo, motivo);
              }
            },
            child: Text(l.rechazar),
          ),
        ],
      ),
    );
    if (respuesta == null || !context.mounted) return;
    try {
      await vm.resolverPublicacion(post.id, aprobar: false, motivo: respuesta);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.errorGuardarGestion)),
        );
      }
    }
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
    final rango = ministry?.datos['rangoEdad'];
    final minimo = TextEditingController(text: rango is Map ? "${rango['edadMinima'] ?? 0}" : '0');
    final maximo = TextEditingController(text: rango is Map ? "${rango['edadMaxima'] ?? 120}" : '120');
    final horario = TextEditingController(text: ministry?.texto('horario') ?? '');
    final lugar = TextEditingController(text: ministry?.texto('lugar') ?? '');
    final imagenes = <String, Uint8List>{};
    final formulario = GlobalKey<FormState>();
    bool ocupado = false;
    String? mensaje;
    final leaders = vm.usuarios
        .where((u) => u.texto('idRol') == 'lider')
        .toList();
    final categorias = vm.categoriasMinisterios;
    final anterior = ministry?.texto('idCategoria') ?? '';
    var categoriaId = categorias.containsKey(anterior) ? anterior : '';
    final oldLeaderId = ministry?.texto('idLider');
    String? leaderId = oldLeaderId != null && oldLeaderId.isNotEmpty
        ? oldLeaderId
        : null;
    final existingLeaderMissing =
        leaderId != null && !leaders.any((leader) => leader.id == leaderId);
    final dialogo = DialogRoute<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AdminDialog(
          title: ministry == null
              ? l10n.crearMinisterio
              : l10n.editarMinisterio,
          content: Form(key: formulario, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                validator: (valor) => (valor?.trim().isEmpty ?? true) ? l10n.errCampoRequerido : null,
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
              AppDropdownFormField<String>(
                initialValue: categoriaId,
                decoration: InputDecoration(labelText: l10n.categoriaBoletin),
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.sinCategoria)),
                  for (final categoria in categorias.entries)
                    DropdownMenuItem(
                      value: categoria.key,
                      child: Text(categoria.value, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: ocupado ? null : (valor) => categoriaId = valor ?? '',
              ),
              const SizedBox(height: 12),
              for (final campo in [
                (minimo, l10n.ministerioEdadMinima),
                (maximo, l10n.ministerioEdadMaxima),
              ]) ...[
                AppTextField(
                  controller: campo.$1,
                  hint: campo.$2,
                  mostrarEtiqueta: true,
                  keyboardType: TextInputType.number,
                  validator: (_) {
                    final desde = int.tryParse(minimo.text.trim());
                    final hasta = int.tryParse(maximo.text.trim());
                    return desde != null && hasta != null && desde >= 0 &&
                        hasta <= 120 && desde <= hasta ? null : l10n.ministerioEdadInvalida;
                  },
                ),
                const SizedBox(height: 12),
              ],
              for (final campo in [
                (horario, l10n.ministerioReuniones),
                (lugar, l10n.lugar),
              ]) ...[
                AppTextField(
                  controller: campo.$1,
                  hint: campo.$2,
                  mostrarEtiqueta: true,
                ),
                const SizedBox(height: 12),
              ],
              for (final (campo, etiqueta) in [
                ('imagenFondo', l10n.elegirPortada),
                ('logo', l10n.elegirLogoMinisterio),
              ]) ...[
                if (imagenes[campo] case final bytes?)
                  Image.memory(bytes, height: 76, fit: BoxFit.contain)
                else if ((ministry?.texto(campo) ?? '').isNotEmpty)
                  SizedBox(height: 76, child: AppImagen(url: ministry!.texto(campo), fit: BoxFit.contain)),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: Text(etiqueta),
                  onPressed: ocupado ? null : () async {
                    setDialogState(() { ocupado = true; mensaje = null; });
                    try {
                      final bytes = await ImagenSubidaService.elegir(logo: campo == 'logo');
                      if (dialogContext.mounted && bytes != null) {
                        setDialogState(() => imagenes[campo] = bytes);
                      }
                    } catch (error) {
                      if (dialogContext.mounted) {
                        setDialogState(() => mensaje = _errorImagen(l10n, error));
                      }
                    } finally {
                      if (dialogContext.mounted) setDialogState(() => ocupado = false);
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              Text(l10n.formatosImagenSubida),
              if (ocupado) const AppCarga(),
              if (mensaje case final error?) Text(error, style: TextStyle(color: Theme.of(dialogContext).colorScheme.error)),
              AppDropdownFormField<String?>(
                initialValue: leaderId,
                decoration: InputDecoration(labelText: l10n.asignarLider),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.sinLider),
                  ),
                  if (existingLeaderMissing)
                    DropdownMenuItem<String?>(
                      value: oldLeaderId,
                      child: Text(oldLeaderId!),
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
          )),
          onSave: ocupado ? null : () async {
            if (formulario.currentState?.validate() != true) return;
            setDialogState(() { ocupado = true; mensaje = null; });
            try {
              await vm.guardarMinisterio(ministry?.id, {
                'nombre': name.text.trim(),
                'descripcion': description.text.trim(),
                'idLider': leaderId,
                if (ministry == null || categoriaId.isNotEmpty || categorias.containsKey(anterior))
                  'idCategoria': categoriaId,
                'horario': horario.text.trim(),
                'lugar': lugar.text.trim(),
                'rangoEdad': {
                  'edadMinima': int.parse(minimo.text.trim()),
                  'edadMaxima': int.parse(maximo.text.trim()),
                },
                if (ministry == null) ...{
                  'detalle': '',
                  'activo': true,
                  'publico': true,
                },
              }, imagenes: Map.of(imagenes));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            } catch (_) {
              if (dialogContext.mounted) {
                setDialogState(() {
                  ocupado = false;
                  mensaje = l10n.errorGuardarGestion;
                });
              }
            }
          },
        ),
      ),
    );
    await Navigator.of(context, rootNavigator: true).push(dialogo);
    await dialogo.completed;
    name.dispose();
    description.dispose();
    for (final campo in [minimo, maximo, horario, lugar]) {
      campo.dispose();
    }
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
    final dialogo = DialogRoute<Map<String, String>>(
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
              AppDropdownFormField<String>(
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
    final values = await Navigator.of(context, rootNavigator: true).push(dialogo);
    await dialogo.completed;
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
    Uint8List? portada;
    bool procesando = false;
    String? errorImagen;
    void liberarControles() {
      title.dispose();
      details.dispose();
      place.dispose();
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
    var membresia = event?.booleano('membresia') ?? false;
    final horarioValido =
        horaFin.hour * 60 + horaFin.minute >
        horaInicio.hour * 60 + horaInicio.minute;
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refrescar) => AdminDialog(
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.membresia),
              value: membresia,
              onChanged: (v) => refrescar(() => membresia = v),
            ),
            const SizedBox(height: 12),
            if (portada case final bytes?)
              Image.memory(bytes, height: 76, fit: BoxFit.contain)
            else if ((event?.texto('imagenPortada') ?? '').isNotEmpty)
              SizedBox(
                height: 76,
                child: AppImagen(url: event!.texto('imagenPortada'), fit: BoxFit.contain),
              ),
            OutlinedButton.icon(
              icon: const Icon(Icons.image_outlined),
              label: Text(l10n.elegirPortada),
              onPressed: procesando ? null : () async {
                refrescar(() { procesando = true; errorImagen = null; });
                try {
                  final bytes = await ImagenSubidaService.elegir();
                  if (dialogContext.mounted && bytes != null) {
                    refrescar(() => portada = bytes);
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    refrescar(() => errorImagen = _errorImagen(l10n, error));
                  }
                } finally {
                  if (dialogContext.mounted) refrescar(() => procesando = false);
                }
              },
            ),
            Text(l10n.formatosImagenSubida),
            if (procesando) const AppCarga(),
            if (errorImagen case final error?) Text(error),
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
        onSave: horarioValido && !procesando
            ? () => Navigator.pop(dialogContext, [
                title.text.trim(),
                details.text.trim(),
                place.text.trim(),
                _formatoHora(horaInicio),
                _formatoHora(horaFin),
              ])
            : null,
        ),
      ),
    );
    if (values != null && context.mounted && values.first.isNotEmpty) {
      try {
        await vm.guardarEvento(event?.id, {
          'titulo': values[0],
          'texto': values[1],
          'lugar': values[2],
          'fecha': date,
          'horaInicio': values[3],
          'horaFin': values[4],
          'membresia': membresia,
          'activo': true,
          'idMinisterio': event?.datos['idMinisterio'],
          'idCategoria': event?.datos['idCategoria'],
          'idAutor': event?.texto('idAutor'),
          'contadorAsistentes': event?.entero('contadorAsistentes') ?? 0,
        }, portada: portada);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
        }
      }
    }
    liberarControles();
  }

  String _errorImagen(AppLocalizations l10n, Object error) =>
      switch (error is FormatException ? error.message : '') {
        'formato' || 'tamano-original' => l10n.formatosImagenSubida,
        'tamano-comprimido' => l10n.imagenDemasiadoGrande,
        _ => l10n.errorProcesarImagen,
      };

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

  static Map<AdminSeccion, String> _labels(AppLocalizations l10n) => {
    AdminSeccion.resumen: l10n.adminResumen,
    AdminSeccion.usuarios: l10n.adminUsuarios,
    AdminSeccion.miembros: l10n.miembros,
    AdminSeccion.autorizaciones: l10n.registroAutorizaciones,
    AdminSeccion.ministerios: l10n.adminMinisterios,
    AdminSeccion.publicaciones: l10n.adminBoletin,
    AdminSeccion.eventos: l10n.adminEventos,
    AdminSeccion.finanzas: l10n.panelFinanzas,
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

const _background = Color(0xff121212),
    _surface = Color(0xff1c1c1c),
    _raised = Color(0xff262626),
    _muted = Color(0xff9a9a9a),
    _gold = Color(0xffd8b24b);
const _label = TextStyle(fontSize: 12, letterSpacing: 1.8, color: _muted);
const _detail = TextStyle(fontSize: 13, color: _muted);
TextStyle _bold(double size, [Color color = Colors.white]) =>
    TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: color);
Widget _recordText(String title, String detail) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(title, style: _bold(16)),
    Text(detail, style: _detail),
  ],
);
Widget _badge(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  decoration: BoxDecoration(
    color: _raised,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text(text, style: const TextStyle(fontSize: 12, color: _gold)),
);
