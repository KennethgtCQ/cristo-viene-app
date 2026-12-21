import '../../../core/widgets/app_carga.dart';
import 'dart:async';

import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/lista_paginada.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_cabecera.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';
import 'predica_detalle_screen.dart';

class PredicasScreen extends StatefulWidget {
  const PredicasScreen({super.key});

  @override
  State<PredicasScreen> createState() => _PredicasScreenState();
}

class _PredicasScreenState extends State<PredicasScreen> {
  String _consulta = '';
  Timer? _espera;

  void _buscar(String valor) {
    _espera?.cancel();
    final texto = valor.trim().toLowerCase();
    if (texto == _consulta) return;
    _espera = Timer(const Duration(milliseconds: 500), () {
      setState(() => _consulta = texto);
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.margenBarra,
            ),
            child: AppCabecera(titulo: l10n.navPredicas),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingPantalla,
            ),
            child: AppTextField(
              hint: l10n.buscar,
              icono: AppIcons.buscar,
              onChanged: _buscar,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListaPaginada<Predica>(
              esqueleto: const EsqueletoLista(TipoTarjeta.predica),
              key: ValueKey(_consulta),
              primera: () =>
                  context.read<ContenidoRepository>().predicas(_consulta),
              id: (p) => p.id,
              builder: (context, lista, pie) {
                if (lista.isEmpty) {
                  return Center(child: Text(l10n.sinContenido));
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingPantalla,
                    12,
                    AppSizes.paddingPantalla,
                    24,
                  ),
                  itemCount: lista.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => i < lista.length
                      ? TarjetaPredica(predica: lista[i])
                      : pie,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TarjetaPredica extends StatelessWidget {
  const TarjetaPredica({super.key, required this.predica});
  final Predica predica;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    final portada = predica.imagenUrl;
    final alternativa = Center(
      child: AppIcon(AppIcons.navPredicas, size: 28, color: t.secundario),
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 9, 20, 9),
      onTap: predica.permalink.isEmpty
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PredicaDetalleScreen(predica: predica),
              ),
            ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox.square(
              dimension: 72,
              child: ColoredBox(
                color: t.campoFondo,
                child: portada.isEmpty
                    ? alternativa
                    : Image.network(
                        portada,
                        frameBuilder: AppCarga.imagen,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => alternativa,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (predica.serie.isNotEmpty) ...[
                  Text(
                    predica.serie,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.legalFecha,
                  ),
                  const SizedBox(height: 5),
                ],
                Text(
                  predica.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.campo,
                ),
                const SizedBox(height: 4),
                Text(l10n.minutos(predica.minutos), style: t.lugar),
              ],
            ),
          ),
          if (predica.permalink.isNotEmpty) ...[
            const SizedBox(width: 10),
            const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF606060),
              ),
              child: SizedBox.square(
                dimension: 44,
                child: Center(child: AppIcon(AppIcons.playPredica, size: 12)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
