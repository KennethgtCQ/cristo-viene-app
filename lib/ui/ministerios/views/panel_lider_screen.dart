import '../../../core/widgets/esqueleto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../data/models/ministerio_gestion.dart';
import '../../../data/repositories/ministerio_gestion_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/ministerio_gestion_view_model.dart';

class PanelLiderScreen extends StatelessWidget {
  const PanelLiderScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        MinisterioGestionViewModel(context.read<MinisterioGestionRepository>())
          ..cargarMinisterios(),
    child: const _PanelLiderContenido(),
  );
}

class _PanelLiderContenido extends StatelessWidget {
  const _PanelLiderContenido();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<MinisterioGestionViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.panelLider,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/mas'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                18,
                AppSizes.paddingPantalla,
                12,
              ),
              child: Text(
                l10n.tusMinisterios,
                style: t.subtitulo.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: vm.cargando && vm.ministerios.isEmpty
                  ? const EsqueletoLista(TipoTarjeta.resumen)
                  : vm.error != null && vm.ministerios.isEmpty
                  ? _ErrorPanel(onRetry: vm.cargarMinisterios)
                  : vm.ministerios.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.paddingPantalla),
                        child: Text(
                          l10n.perfilSinMinisterio,
                          style: t.descripcion,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.paddingPantalla,
                        4,
                        AppSizes.paddingPantalla,
                        24,
                      ),
                      itemCount: vm.ministerios.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _MinisterioCard(ministerio: vm.ministerios[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MinisterioCard extends StatelessWidget {
  const _MinisterioCard({required this.ministerio});
  final MinisterioGestion ministerio;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: t.campoFondo,
      borderRadius: BorderRadius.circular(AppSizes.radio),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radio),
        onTap: () => context.push(
          '/lider/ministerios/${ministerio.id}',
          extra: ministerio,
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: t.acento,
                foregroundColor: t.sobreAcento,
                child: const Icon(Icons.groups_outlined),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ministerio.nombre,
                      style: t.cardTitulo.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    if (ministerio.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ministerio.descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.cardDetalle,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      ministerio.activo
                          ? l10n.ministerioActivo
                          : l10n.ministerioInactivo,
                      style: t.lugar,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: t.secundario),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.onRetry});
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.errorCargarGestion,
              style: t.descripcion,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: Text(l10n.reintentar)),
          ],
        ),
      ),
    );
  }
}
