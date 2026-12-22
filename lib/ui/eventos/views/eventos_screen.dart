import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/lista_paginada.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_cabecera.dart';
import '../../../core/widgets/app_tabs.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/tarjeta_evento.dart';

class EventosScreen extends StatefulWidget {
  const EventosScreen({super.key});

  @override
  State<EventosScreen> createState() => _EventosScreenState();
}

class _EventosScreenState extends State<EventosScreen> {
  String consulta = '';
  int version = 0, _pestana = 0;
  Future<void> _recargar() async => setState(() => version++);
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
            child: AppCabecera(titulo: l10n.navEventos),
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
          AppTabs(
            etiquetas: [l10n.proximos, l10n.pasados],
            seleccionada: _pestana,
            onSeleccion: (i) => setState(() => _pestana = i),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListaPaginada<Evento>(
              esqueleto: const EsqueletoLista(TipoTarjeta.evento),
              primera: () => context.read<ContenidoRepository>().paginaEventos(
                _pestana != 0,
              ),
              key: ValueKey((_pestana, version)),
              id: (item) => item.id,
              builder: (context, todos, pie) {
                final lista =
                    todos
                        .where(
                          (e) => _pestana == 0 ? e.esProximo : !e.esProximo,
                        )
                        .where(
                          (e) => ('${e.titulo} ${e.lugar} ${e.texto}')
                              .toLowerCase()
                              .contains(consulta),
                        )
                        .toList()
                      ..sort(
                        (a, b) => _pestana == 0
                            ? a.inicio.compareTo(b.inicio)
                            : b.inicio.compareTo(a.inicio),
                      );
                if (lista.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _recargar,
                    child: ListView(
                      children: [
                        SizedBox(
                          height: 240,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [Text(l10n.sinContenido), pie],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _recargar,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.paddingPantalla,
                      0,
                      AppSizes.paddingPantalla,
                      24,
                    ),
                    itemCount: lista.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => i == lista.length
                        ? pie
                        : TarjetaEvento(
                            evento: lista[i],
                            pesoTitulo: FontWeight.w400,
                            onTap: () =>
                                context.push('/eventos/${lista[i].id}'),
                          ),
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
