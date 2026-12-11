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
  static const _tamanoPagina = 20;
  int _visibles = _tamanoPagina;
  String _consulta = '';
  late Future<List<Predica>> _datos = _cargar();

  List<Predica>? copia;
  @override
  void initState() {
    super.initState();
    _mostrarGuardadas();
  }

  Future<void> _mostrarGuardadas() async {
    try {
      final datos = await context
          .read<ContenidoRepository>()
          .predicasGuardadas();
      if (mounted && datos != null) {
        setState(
          () => copia = datos..sort((a, b) => b.fecha.compareTo(a.fecha)),
        );
      }
    } catch (_) {
      // La carga principal recupera el catálogo si la copia local no está disponible.
    }
  }

  Future<List<Predica>> _cargar() async {
    final predicas = await context.read<ContenidoRepository>().predicas();
    return predicas.toList()..sort((a, b) => b.fecha.compareTo(a.fecha));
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
              onChanged: (valor) =>
                  setState(() {
                    _consulta = valor.trim().toLowerCase();
                    _visibles = _tamanoPagina;
                  }),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Predica>>(
              future: _datos,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done &&
                    copia == null) {
                  return const EsqueletoLista();
                }
                if (snapshot.hasError && copia == null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.errorCargarGestion,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () => setState(() => _datos = _cargar()),
                          child: Text(l10n.reintentar),
                        ),
                      ],
                    ),
                  );
                }
                final lista = (snapshot.data ?? copia ?? const <Predica>[])
                    .where(
                      (p) => '${p.titulo} ${p.serie} ${p.autor}'
                          .toLowerCase()
                          .contains(_consulta),
                    )
                    .toList();
                if (lista.isEmpty) {
                  return Center(child: Text(l10n.sinContenido));
                }

                final visibles = lista.take(_visibles).toList();
                final hayMas = visibles.length < lista.length;
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingPantalla,
                    0,
                    AppSizes.paddingPantalla,
                    24,
                  ),
                  itemCount: visibles.length + (hayMas ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) =>
                      i < visibles.length
                      ? _TarjetaPredica(predica: visibles[i])
                      : TextButton(
                          onPressed: () => setState(() => _visibles += _tamanoPagina),
                          child: Text(l10n.cargarMasPredicas),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaPredica extends StatelessWidget {
  const _TarjetaPredica({required this.predica});
  final Predica predica;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = AppLocalizations.of(context);
    final portada = predica.imagenUrl;
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radio),
          child: SizedBox.square(
            dimension: 56,
            child: ColoredBox(
              color: t.campoFondo,
              child: portada.isEmpty
                  ? Center(
                      child: AppIcon(
                        AppIcons.navPredicas,
                        size: 28,
                        color: t.secundario,
                      ),
                    )
                  : Image.network(
                      portada,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: AppIcon(
                          AppIcons.navPredicas,
                          size: 28,
                          color: t.secundario,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        title: Text(predica.titulo, style: t.eventoTitulo),
        subtitle: Text(
          [
            predica.serie,
            predica.autor,
            l10n.minutos(predica.minutos),
          ].where((parte) => parte.isNotEmpty).join(' · '),
          style: t.cardDetalle,
        ),
        trailing: predica.permalink.isEmpty
            ? null
            : Icon(Icons.play_arrow_rounded, size: 28, color: t.acento),
        onTap: predica.permalink.isEmpty
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PredicaDetalleScreen(predica: predica),
                ),
              ),
      ),
    );
  }
}
