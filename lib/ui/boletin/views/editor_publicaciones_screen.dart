import '../../../core/widgets/app_carga.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../data/models/editor_publicacion.dart';
import '../../../data/repositories/editor_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/editor_view_model.dart';

class EditorPublicacionesScreen extends StatelessWidget {
  const EditorPublicacionesScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        EditorViewModel(context.read<EditorRepository>())..cargar(),
    child: const _EditorPublicacionesContenido(),
  );
}

class _EditorPublicacionesContenido extends StatefulWidget {
  const _EditorPublicacionesContenido();

  @override
  State<_EditorPublicacionesContenido> createState() =>
      _EditorPublicacionesContenidoState();
}

class _EditorPublicacionesContenidoState
    extends State<_EditorPublicacionesContenido> {
  String _filtro = 'todas';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<EditorViewModel>();
    final publicaciones = vm.publicaciones.where((p) {
      return switch (_filtro) {
        'borrador' => p.estado == 'borrador',
        'enRevision' => p.estado == 'enRevision',
        'publicada' => p.estado == 'publicada',
        _ => true,
      };
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.panelEditor,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/mas'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                16,
                AppSizes.paddingPantalla,
                12,
              ),
              child: AppButton(
                texto: l10n.crearPublicacion,
                onPressed: () => _abrirFormulario(context),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingPantalla,
              ),
              child: Row(
                children: [
                  _FiltroChip(
                    titulo: l10n.todosEstados,
                    id: 'todas',
                    seleccionado: _filtro == 'todas',
                    onTap: (id) => setState(() => _filtro = id),
                  ),
                  _FiltroChip(
                    titulo: l10n.estadoBorrador,
                    id: 'borrador',
                    seleccionado: _filtro == 'borrador',
                    onTap: (id) => setState(() => _filtro = id),
                  ),
                  _FiltroChip(
                    titulo: l10n.estadoEnRevision,
                    id: 'enRevision',
                    seleccionado: _filtro == 'enRevision',
                    onTap: (id) => setState(() => _filtro = id),
                  ),
                  _FiltroChip(
                    titulo: l10n.estadoPublicada,
                    id: 'publicada',
                    seleccionado: _filtro == 'publicada',
                    onTap: (id) => setState(() => _filtro = id),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: vm.cargando && vm.publicaciones.isEmpty
                  ? const Center(child: AppCarga.pantalla())
                  : vm.error != null && vm.publicaciones.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.errorEditor,
                          style: t.descripcion,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : publicaciones.isEmpty
                  ? Center(
                      child: Text(
                        l10n.sinPublicacionesEditor,
                        style: t.descripcion,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: vm.cargar,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.paddingPantalla,
                          4,
                          AppSizes.paddingPantalla,
                          28,
                        ),
                        itemCount: publicaciones.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _TarjetaEditor(publicacion: publicaciones[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _abrirFormulario(
  BuildContext context, {
  PublicacionEditor? publicacion,
  bool solicitudCambio = false,
}) async {
  final resultado = await context.push<bool>(
    '/editor/formulario',
    extra: EditorFormularioArgs(
      publicacion: publicacion,
      solicitudCambio: solicitudCambio,
    ),
  );
  if (resultado == true && context.mounted) {
    await context.read<EditorViewModel>().cargar();
  }
}

class _FiltroChip extends StatelessWidget {
  const _FiltroChip({
    required this.titulo,
    required this.id,
    required this.seleccionado,
    required this.onTap,
  });
  final String titulo;
  final String id;
  final bool seleccionado;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(titulo),
        selected: seleccionado,
        onSelected: (_) => onTap(id),
        selectedColor: t.acento,
        backgroundColor: t.tabNoSeleccionada,
        labelStyle: TextStyle(
          color: seleccionado ? t.sobreAcento : t.principal,
        ),
      ),
    );
  }
}

class _TarjetaEditor extends StatelessWidget {
  const _TarjetaEditor({required this.publicacion});
  final PublicacionEditor publicacion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    final estado = switch (publicacion.estado) {
      'borrador' => l10n.estadoBorrador,
      'enRevision' => l10n.estadoEnRevision,
      'publicada' => l10n.estadoPublicada,
      _ => publicacion.estado,
    };
    return Card(
      color: t.campoFondo,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    publicacion.titulo,
                    style: t.cardTitulo.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                _EstadoPill(
                  texto: estado,
                  color: publicacion.estado == 'publicada'
                      ? t.acento
                      : t.secundario,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(publicacion.categoria, style: t.lugar),
            if (publicacion.motivoRechazo?.isNotEmpty == true) ...[
              const SizedBox(height: 10),
              Text(
                '${l10n.motivoRechazo}: ${publicacion.motivoRechazo}',
                style: t.errorTexto,
              ),
            ],
            const SizedBox(height: 12),
            if (publicacion.estado == 'borrador')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          _abrirFormulario(context, publicacion: publicacion),
                      child: Text(l10n.editarBorrador),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _enviarRevision(context, publicacion),
                      child: Text(l10n.enviarRevision),
                    ),
                  ),
                ],
              )
            else if (publicacion.estado == 'enRevision')
              OutlinedButton.icon(
                onPressed: () => _cancelarRevision(context, publicacion),
                icon: const Icon(Icons.undo),
                label: Text(l10n.cancelarRevision),
              )
            else if (publicacion.estado == 'publicada')
              OutlinedButton.icon(
                onPressed: () => _abrirFormulario(
                  context,
                  publicacion: publicacion,
                  solicitudCambio: true,
                ),
                icon: AppIcon(AppIcons.editarNoticia, size: 18, color: t.principal),
                label: Text(l10n.solicitarCambio),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _enviarRevision(
    BuildContext context,
    PublicacionEditor publicacion,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<EditorViewModel>().enviarARevision(publicacion.id);
      if (!context.mounted) return;
      await context.read<EditorViewModel>().cargar();
      if (context.mounted) _mensaje(context, l10n.publicacionEnviada);
    } catch (_) {
      if (context.mounted) _mensaje(context, l10n.errorEditor);
    }
  }

  Future<void> _cancelarRevision(
    BuildContext context,
    PublicacionEditor publicacion,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<EditorViewModel>().cancelarRevision(publicacion.id);
      if (!context.mounted) return;
      await context.read<EditorViewModel>().cargar();
      if (context.mounted) _mensaje(context, l10n.revisionCancelada);
    } catch (_) {
      if (context.mounted) _mensaje(context, l10n.errorEditor);
    }
  }
}

class _EstadoPill extends StatelessWidget {
  const _EstadoPill({required this.texto, required this.color});
  final String texto;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(texto, style: context.tokens.lugar.copyWith(color: color)),
  );
}

void _mensaje(BuildContext context, String texto) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
