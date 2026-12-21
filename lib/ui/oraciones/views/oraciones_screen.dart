import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/lista_paginada.dart';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/foto_autor.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../../../core/constants/app_icons.dart';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/placeholders.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/interacciones_contenido.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/nueva_peticion_dialogo.dart';

class OracionesScreen extends StatefulWidget {
  const OracionesScreen({super.key});

  @override
  State<OracionesScreen> createState() => _OracionesScreenState();
}

class _OracionesScreenState extends State<OracionesScreen> {
  int version = 0;

  Future<void> _nueva() async {
    final enviada = await showDialog<bool>(
      context: context,
      builder: (_) => const NuevaPeticionDialogo(),
    );
    if (enviada == true && mounted) {
      final l10n = AppLocalizations.of(context);
      setState(() => version++);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.peticionEnviada)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.accesoOraciones,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/inicio'),
            ),
            Expanded(
              child: ListaPaginada<Peticion>(
                esqueleto: const EsqueletoLista(TipoTarjeta.oracion, portada: 150),
                key: ValueKey(version),
                primera: context.read<ContenidoRepository>().paginaOraciones,
                id: (p) => p.id,
                builder: (context, lista, pie) {
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.paddingPantalla,
                      8,
                      AppSizes.paddingPantalla,
                      32,
                    ),
                    itemCount: lista.length + 2,
                    itemBuilder: (context, i) {
                      if (i == lista.length + 1) return pie;
                      if (i > 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _TarjetaPeticion(
                            key: ValueKey(lista[i - 1].id),
                            peticion: lista[i - 1],
                            locale: locale,
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppSizes.radio),
                            child: SizedBox(
                              height: 150,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  AppImagen(url: AppPlaceholders.hero),
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0x66000000),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Align(
                                      alignment: Alignment.bottomLeft,
                                      child: Text(
                                        l10n.peticionesTitulo,
                                        style: t.titulo.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.peticionesDescripcion,
                            style: t.subtituloTenue,
                          ),
                          const SizedBox(height: 18),
                          AppButton(
                            texto: l10n.agregarPeticion,
                            onPressed: _nueva,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            texto: l10n.misPeticionesTitulo,
                            tipo: AppButtonTipo.cerrar,
                            onPressed: () => context.push('/oraciones/mias'),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de petición: autor (o anónimo), fecha, texto y contadores.
class _TarjetaPeticion extends StatelessWidget {
  const _TarjetaPeticion({
    super.key,
    required this.peticion,
    required this.locale,
  });

  final Peticion peticion;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final nombre = peticion.anonima ? l10n.anonimo : peticion.autor;
    final foto = context.select<AuthViewModel?, String>((auth) {
      if (peticion.anonima) return '';
      final usuario = auth?.usuario;
      if (usuario != null &&
          usuario.idUsuario == peticion.idAutor &&
          usuario.fotoUrl.isNotEmpty) {
        return usuario.fotoUrl;
      }
      return peticion.autorFotoUrl;
    });

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FotoAutor(
                url: foto,
                tamano: 24,
                alternativa: AppIcon(
                  AppIcons.sinFoto,
                  size: 24,
                  color: t.secundario,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(nombre, style: t.cardTitulo)),
            ],
          ),
          Text(DateFormat.yMMMd(locale).format(peticion.fecha), style: t.hora),
          const SizedBox(height: 10),
          Text(peticion.texto, style: t.descripcion),
          const SizedBox(height: 12),
          Divider(color: t.divisor, height: 1),
          const SizedBox(height: 10),
          InteraccionesContenido(
            key: ValueKey(peticion.id),
            coleccion: 'peticionesOracion',
            id: peticion.id,
            reacciones: peticion.oraciones,
            comentarios: peticion.comentarios,
          ),
        ],
      ),
    );
  }
}
