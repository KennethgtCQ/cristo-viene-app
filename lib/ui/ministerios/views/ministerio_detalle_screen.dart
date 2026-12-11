import '../../../data/services/solicitud_ministerio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../data/models/contenido.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../eventos/widgets/tarjeta_evento.dart';

class MinisterioDetalleScreen extends StatelessWidget {
  const MinisterioDetalleScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final repo = context.read<ContenidoRepository>();

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Ministerio?>(
          future: repo.ministerio(id),
          builder: (context, snap) {
            final m = snap.data;
            if (m == null) {
              return Column(
                children: [
                  AppEncabezado(titulo: '', onAtras: () => context.canPop() ? context.pop() : context.go('/ministerios')),
                  Expanded(child: Center(child: Text(l10n.sinContenido))),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppEncabezado(titulo: m.nombre, onAtras: () => context.canPop() ? context.pop() : context.go('/ministerios')),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(AppSizes.paddingPantalla, 12, AppSizes.paddingPantalla, 32),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radio),
                        child: SizedBox(height: 200, width: double.infinity, child: AppImagen(url: m.imagenUrl)),
                      ),
                      if (m.logoUrl.isNotEmpty && m.logoUrl != m.imagenUrl)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: SizedBox(
                            height: 52,
                            child: AppImagen(url: m.logoUrl, fit: BoxFit.contain),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _Dato(etiqueta: l10n.ministerioEdades, valor: m.edades),
                          _Dato(etiqueta: l10n.ministerioReuniones, valor: m.reunion),
                          _Dato(etiqueta: l10n.ministerioLugar, valor: m.lugar),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(l10n.sobreEsteMinisterio, style: t.subtitulo),
                      const SizedBox(height: 8),
                      Text(m.descripcion, style: t.descripcion),
                      const SizedBox(height: 28),
                      Text(l10n.proximosEventos, style: t.subtitulo),
                      const SizedBox(height: 12),
                      if (m.eventos.isEmpty)
                        Text(l10n.sinContenido, style: t.descripcion)
                      else
                        for (final e in m.eventos) ...[
                          TarjetaEvento(evento: e),
                          const SizedBox(height: 12),
                        ],
                      const SizedBox(height: 16),
                      _Unirme(id:id),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: t.lugar),
          const SizedBox(height: 4),
          Text(valor, style: t.cardTitulo),
        ],
      ),
    );
  }
}

class _Unirme extends StatefulWidget{
 const _Unirme({required this.id});final String id;
 @override State<_Unirme> createState()=>_UnirmeState();
}
class _UnirmeState extends State<_Unirme>{
 late final estado=SolicitudMinisterio.estado(widget.id);
 bool enviando=false;
 @override Widget build(BuildContext context)=>StreamBuilder<String?>(stream:estado,builder:(context,s){
 final l=AppLocalizations.of(context);
 final texto=switch(s.data){'activo'=>'Ya eres miembro','pendiente'=>'Solicitud pendiente',_=>l.unirme};
 return AppButton(texto:s.hasError?l.errorCargarGestion:texto,cargando:enviando||s.connectionState==ConnectionState.waiting,onPressed:s.hasError||s.data=='activo'||s.data=='pendiente'?null:()async{
 setState(()=>enviando=true);
 try{await SolicitudMinisterio.enviar(widget.id);}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(l.errorGuardarGestion)));}
 finally{if(mounted)setState(()=>enviando=false);}
 });
 });
}
