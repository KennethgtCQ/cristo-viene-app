import '../../../core/widgets/esqueleto.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_cabecera.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../core/widgets/app_tabs.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';

const _cuadricula = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 260,
  mainAxisSpacing: 14,
  crossAxisSpacing: 14,
  childAspectRatio: 1.35,
);

class MinisteriosScreen extends StatefulWidget {
  const MinisteriosScreen({super.key});

  @override
  State<MinisteriosScreen> createState() => _MinisteriosScreenState();
}

class _MinisteriosScreenState extends State<MinisteriosScreen> {
  String consulta = '';
  String? seleccion;
  late Future<(List<Ministerio>, Map<String, String>)> carga = cargar();

  Future<(List<Ministerio>, Map<String, String>)> cargar() {
    final repo = context.read<ContenidoRepository>();
    return (repo.ministerios(), repo.categoriasMinisterios()).wait;
  }

  Future<void> actualizar() async {
    setState(() => carga = cargar());
    // FutureBuilder presenta el error y permite reintentar.
    await carga.then<void>((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.margenBarra,
            ),
            child: AppCabecera(titulo: l10n.navMinisterios),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingPantalla,
            ),
            child: AppTextField(
              hint: l10n.buscar,
              icono: AppIcons.buscar,
              onChanged: (v) =>
                  setState(() => consulta = v.trim().toLowerCase()),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder(
              future: carga,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: TextButton(
                      onPressed: actualizar,
                      child: Text(l10n.reintentar),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingPantalla,
                    ),
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: _cuadricula,
                    itemCount: 8,
                    itemBuilder: (_, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                      child: const EsqueletoImagen(),
                    ),
                  );
                }
                final (todos, categorias) = snapshot.requireData;
                final grupos = <String, List<Ministerio>>{};
                for (final ministerio in todos) {
                  final id = categorias.containsKey(ministerio.categoriaId)
                      ? ministerio.categoriaId
                      : '';
                  (grupos[id] ??= []).add(ministerio);
                }
                final opciones = {
                  for (final id in categorias.keys)
                    if (grupos.containsKey(id)) id: categorias[id]!,
                  if (grupos.containsKey('')) '': l10n.sinCategoria,
                };
                final ids = opciones.keys.toList();
                final actual = opciones.containsKey(seleccion)
                    ? seleccion
                    : ids.firstOrNull;
                final lista = (grupos[actual] ?? const <Ministerio>[])
                    .where((m) => m.nombre.toLowerCase().contains(consulta))
                    .toList();
                return Column(
                  children: [
                    if (actual != null) ...[
                      AppTabs(
                        etiquetas: opciones.values.toList(),
                        seleccionada: ids.indexOf(actual),
                        onSeleccion: (i) => setState(() => seleccion = ids[i]),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: actualizar,
                        child: CustomScrollView(
                          key: ValueKey((actual, consulta)),
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            if (lista.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(child: Text(l10n.sinContenido)),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSizes.paddingPantalla,
                                  0,
                                  AppSizes.paddingPantalla,
                                  24,
                                ),
                                sliver: SliverGrid.builder(
                                  gridDelegate: _cuadricula,
                                  itemCount: lista.length,
                                  itemBuilder: (_, i) =>
                                      _TarjetaMinisterio(ministerio: lista[i]),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaMinisterio extends StatelessWidget {
  const _TarjetaMinisterio({required this.ministerio});

  final Ministerio ministerio;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radio),
      child: Material(
        child: InkWell(
          onTap: () => context.push('/ministerios/${ministerio.id}'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImagen(url: ministerio.imagenUrl),
              const DecoratedBox(
                decoration: BoxDecoration(color: Color(0x66000000)),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        ministerio.nombre,
                        style: t.cardTitulo.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const AppIcon(
                      AppIcons.flechaDerecha,
                      size: 16,
                      color: Colors.white,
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
