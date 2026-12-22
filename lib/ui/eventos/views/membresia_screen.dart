import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_carga.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/selector_direccion.dart';
import '../../../data/models/catalogo_membresia.dart';
import '../../../data/models/familia.dart';
import '../../../data/repositories/contenido_repository.dart';
import '../../../data/repositories/familia_repository.dart';
import '../../../data/services/imagen_subida_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_models/auth_view_model.dart';

enum _Paso {
  civil,
  tel,
  direccion,
  asiste,
  bautizado,
  recibe,
  grupos,
  da,
  sirve,
  ministerios,
  foto,
  resumen,
}

class MembresiaScreen extends StatefulWidget {
  const MembresiaScreen({
    super.key,
    required this.idEvento,
    this.seleccionarFoto = ImagenSubidaService.elegir,
  });
  final Future<Uint8List?> Function({required ImageSource source})
  seleccionarFoto;
  final String idEvento;
  @override
  State<MembresiaScreen> createState() => _MembresiaScreenState();
}

class _MembresiaScreenState extends State<MembresiaScreen> {
  late Future<CatalogoMembresia> carga = cargar();
  final tel = TextEditingController(), fecha = TextEditingController();
  final respuestas = <_Paso, bool>{};
  final grupos = <String>{}, ministerios = <String>{};
  late DireccionHogar direccion;
  late String uid;
  String? civil, error;
  String filtro = '';
  Uint8List? foto;
  bool ocupado = false, enviado = false;
  _Paso paso = _Paso.civil;
  bool bienvenida = true;
  Timer? avance;
  List<_Paso> get pasos => _Paso.values
      .where(
        (p) => switch (p) {
          _Paso.grupos => respuestas[_Paso.recibe] == true,
          _Paso.ministerios => respuestas[_Paso.sirve] == true,
          _ => true,
        },
      )
      .toList();
  String get numero => tel.text.replaceAll(RegExp(r'\D'), '');
  AppLocalizations get l => AppLocalizations.of(context);

  Future<CatalogoMembresia> cargar() async {
    final usuario = context.read<AuthViewModel>().usuario!;
    uid = usuario.idUsuario;
    final digitos = usuario.telefono
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^506(?=\d{8}$)'), '');
    tel.text = digitos.length == 8
        ? '${digitos.substring(0, 4)} ${digitos.substring(4)}'
        : '';
    final d = await context.read<FamiliaRepository>().direccion();
    final catalogo = await CatalogoMembresia.local;
    direccion = catalogo.resolver(d);
    return catalogo;
  }

  @override
  void dispose() {
    avance?.cancel();
    tel.dispose();
    fecha.dispose();
    super.dispose();
  }

  void ir(_Paso destino) {
    avance?.cancel();
    FocusScope.of(context).unfocus();
    setState(() {
      bienvenida = false;
      paso = destino;
      filtro = '';
      error = null;
    });
  }

  Future<void> elegirFoto(ImageSource origen) async {
    setState(() {
      ocupado = true;
      error = null;
    });
    try {
      final datos = await widget.seleccionarFoto(source: origen);
      if (datos != null) foto = datos;
    } catch (_) {
      if (mounted) error = l.formatosImagenSubida;
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> avanzar() async {
    if (ocupado) return;
    if (bienvenida) {
      ir(_Paso.civil);
      return;
    }
    final valido = switch (paso) {
      _Paso.civil => civil != null,
      _Paso.tel => numero.length == 8,
      _Paso.direccion => direccion.distrito.isNotEmpty,
      _Paso.asiste => RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(fecha.text),
      _Paso.grupos => grupos.isNotEmpty,
      _Paso.ministerios => ministerios.isNotEmpty,
      _Paso.foto => foto != null,
      _Paso.resumen => true,
      _ => respuestas.containsKey(paso),
    };
    if (!valido) {
      setState(
        () => error = switch (paso) {
          _Paso.tel => l.memTelError,
          _Paso.asiste => l.memFecha,
          _ => l.memRequerido,
        },
      );
      return;
    }
    if (paso != _Paso.resumen) {
      ir(pasos[pasos.indexOf(paso) + 1]);
      return;
    }
    setState(() {
      ocupado = true;
      error = null;
    });
    try {
      final auth = context.read<AuthViewModel>();
      if (auth.usuario?.idUsuario != uid) throw StateError('Sesión cambiada');
      final guardado = await context
          .read<ContenidoRepository>()
          .solicitarMembresia(widget.idEvento, {
            'civil': civil,
            'telefono': numero,
            'asiste': fecha.text,
            'direccion': {
              'provincia': direccion.provincia,
              'canton': direccion.canton,
              'distrito': direccion.distrito,
            },
            for (final item in respuestas.entries) item.key.name: item.value,
            'grupos': grupos.toList(),
            'ministerios': ministerios.toList(),
            'foto': base64Encode(foto!),
          });
      if (!mounted) return;
      auth.reflejarTelefonoGuardado(uid, guardado);
      enviado = true;
    } catch (_) {
      if (mounted) error = l.errorGuardarGestion;
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final visibles = pasos;
    final indice = visibles.indexOf(paso);
    void anterior() {
      avance?.cancel();
      if (indice > 0) {
        ir(visibles[indice - 1]);
      } else {
        setState(() {
          bienvenida = true;
          error = null;
        });
      }
    }

    final total = visibles.length - 1;
    final resumen = paso == _Paso.resumen;
    final preguntas = [
      l.memPregunta0,
      l.memPregunta1,
      l.memPregunta2,
      l.memPregunta3,
      l.memPregunta4,
      l.memPregunta5,
      l.memPregunta6,
      l.memPregunta7,
      l.memPregunta8,
      l.memPregunta9,
      l.memPregunta10,
      l.memPregunta11,
    ];
    final ayuda = switch (paso) {
      _Paso.tel => l.memContacto,
      _Paso.direccion => l.memDonde,
      _Paso.asiste => l.memFecha,
      _Paso.grupos || _Paso.ministerios => l.memVarios,
      _Paso.foto => l.memFoto,
      _ => null,
    };
    return PopScope<bool>(
      canPop: !ocupado && !enviado && bienvenida,
      onPopInvokedWithResult: (ok, _) {
        if (ok || ocupado) return;
        if (enviado) {
          Navigator.of(context).pop(true);
        } else if (!bienvenida) {
          anterior();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: FutureBuilder<CatalogoMembresia>(
                future: carga,
                builder: (context, s) {
                  if (s.hasError) {
                    return TextButton(
                      onPressed: () => setState(() => carga = cargar()),
                      child: Text(l.reintentar),
                    );
                  }
                  if (!s.hasData) return const AppCarga.pantalla();
                  if (enviado) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: t.acento,
                            child: Icon(
                              Icons.check,
                              size: 42,
                              color: t.sobreAcento,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l.memGracias,
                            style: t.titulo,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l.memConfirmado,
                            style: t.descripcion,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(l.aceptar),
                          ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: bienvenida
                                    ? 0
                                    : resumen
                                    ? 1
                                    : (indice + 1) / total,
                                minHeight: 6,
                                color: t.acento,
                                backgroundColor: t.opcionFondo,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              bienvenida
                                  ? ''
                                  : '${resumen ? total : indice + 1} / $total',
                              style: t.cardDetalle,
                            ),
                            IconButton(
                              tooltip: l.cancelar,
                              onPressed: ocupado
                                  ? null
                                  : () => Navigator.pop(context, false),
                              icon: AppIcon(
                                AppIcons.cerrar,
                                size: 20,
                                color: t.principal,
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: IgnorePointer(
                            ignoring: ocupado,
                            child: ListView(
                              key: ValueKey(bienvenida ? null : paso),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.symmetric(vertical: 22),
                              children: bienvenida
                                  ? [
                                      const Align(
                                        alignment: Alignment.centerLeft,
                                        child: AppLogo(ancho: 72),
                                      ),
                                      const SizedBox(height: 26),
                                      Text(
                                        l.memBienvenida,
                                        style: t.titulo.copyWith(
                                          fontSize: 28,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        l.memIntroduccion,
                                        style: t.descripcion.copyWith(
                                          fontSize: 17,
                                          height: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      for (final texto in [
                                        l.memDuracion,
                                        l.memCorrecciones,
                                      ])
                                        Container(
                                          margin: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.tarjetaFondo,
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                          child: Text(
                                            texto,
                                            style: t.cardDetalle.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              color: t.principal,
                                            ),
                                          ),
                                        ),
                                    ]
                                  : [
                                      Text(
                                        resumen
                                            ? l.membresia
                                            : '${indice + 1}  →  ${l.membresia}',
                                        style: t.cardDetalle.copyWith(
                                          color: t.acento,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        preguntas[paso.index],
                                        style: t.titulo.copyWith(height: 1.25),
                                      ),
                                      if (ayuda != null) ...[
                                        const SizedBox(height: 8),
                                        Text(ayuda, style: t.descripcion),
                                      ],
                                      const SizedBox(height: 22),
                                      campo(s.requireData),
                                    ],
                            ),
                          ),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            Expanded(
                              flex: 38,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: t.campoFondo,
                                  foregroundColor: t.principal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  minimumSize: const Size(0, 52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: ocupado || bienvenida
                                    ? null
                                    : anterior,
                                child: Text(l.memAnterior),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 62,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: t.acento,
                                  foregroundColor: t.sobreAcento,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  minimumSize: const Size(0, 52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: ocupado ? null : avanzar,
                                child: ocupado
                                    ? const AppCarga(tamano: 20)
                                    : Text(
                                        bienvenida
                                            ? l.memComenzar
                                            : resumen
                                            ? l.memEnviar
                                            : l.memSiguiente,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget opcion(
    String letra,
    String nombre,
    bool seleccionada,
    VoidCallback elegir,
  ) {
    final t = context.tokens;
    final color = seleccionada ? t.sobreAcento : t.principal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: seleccionada ? t.acento : t.campoFondo,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            avance?.cancel();
            setState(() {
              error = null;
              elegir();
            });
            avance = Timer(const Duration(milliseconds: 260), () {
              if (mounted && ModalRoute.of(context)?.isCurrent == true) {
                avanzar();
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(letra, style: TextStyle(color: color)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nombre,
                    style: context.tokens.descripcion.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget campo(CatalogoMembresia cat) {
    final t = context.tokens;
    switch (paso) {
      case _Paso.civil:
        return Column(
          children: [
            for (final (i, op) in cat.civil.indexed)
              opcion(
                String.fromCharCode(65 + i),
                op,
                civil == op,
                () => civil = op,
              ),
          ],
        );
      case _Paso.direccion:
        return SelectorDireccion(
          catalogo: cat,
          valor: direccion,
          onChanged: (v) => setState(() {
            direccion = v;
            error = null;
          }),
        );
      case _Paso.tel:
      case _Paso.asiste:
        final movil = paso == _Paso.tel;
        return TextField(
          controller: movil ? tel : fecha,
          keyboardType: TextInputType.number,
          style: t.subtitulo,
          decoration: InputDecoration(
            prefixText: movil ? '+506   ' : null,
            hintText: movil ? '8888 8888' : 'MM/AA',
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(movil ? 8 : 4),
            TextInputFormatter.withFunction((_, v) {
              final corte = movil ? 4 : 2;
              final texto = v.text.length <= corte
                  ? v.text
                  : v.text.substring(0, corte) +
                        (movil ? ' ' : '/') +
                        v.text.substring(corte);
              return TextEditingValue(
                text: texto,
                selection: TextSelection.collapsed(offset: texto.length),
              );
            }),
          ],
          onSubmitted: (_) => avanzar(),
        );
      case _Paso.grupos:
      case _Paso.ministerios:
        final lista = paso == _Paso.grupos ? cat.grupos : cat.ministerios;
        final seleccion = paso == _Paso.grupos ? grupos : ministerios;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(hintText: l.buscar),
              onChanged: (s) =>
                  setState(() => filtro = CatalogoMembresia.normalizar(s)),
            ),
            const SizedBox(height: 12),
            Text(
              '${l.memSeleccion}: ${seleccion.length}',
              style: t.cardDetalle,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final item in lista.where(
                  (v) => CatalogoMembresia.normalizar(v).contains(filtro),
                ))
                  FilterChip(
                    label: Text(item, softWrap: true),
                    selected: seleccion.contains(item),
                    selectedColor: t.acento,
                    checkmarkColor: t.sobreAcento,
                    labelStyle: TextStyle(
                      color: seleccion.contains(item)
                          ? t.sobreAcento
                          : t.principal,
                    ),
                    onSelected: (v) => setState(() {
                      if (v) {
                        seleccion.add(item);
                      } else {
                        seleccion.remove(item);
                      }
                      error = null;
                    }),
                  ),
              ],
            ),
          ],
        );
      case _Paso.foto:
        return Column(
          children: [
            Row(
              children: [
                for (final (origen, icono, titulo) in [
                  (ImageSource.gallery, AppIcons.galeria, l.memGaleria),
                  (ImageSource.camera, AppIcons.camara, l.tomarFoto),
                ])
                  Expanded(
                    child: TextButton(
                      onPressed: () => elegirFoto(origen),
                      child: Column(
                        children: [
                          AppIcon(icono, color: t.acento, size: 32),
                          Text(titulo),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (foto != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.memory(foto!, height: 220, fit: BoxFit.cover),
              ),
          ],
        );
      case _Paso.resumen:
        final etiquetas = [
          l.memCivil,
          l.telefonoLabel,
          l.direccion,
          l.memDesde,
          l.memBautizo,
          l.memRecibe,
          l.memGrupo,
          l.memDa,
          l.memSirve,
          l.memEquipo,
          l.memImagen,
        ];
        return Column(
          children: [
            for (final p in pasos.where((p) => p != _Paso.resumen))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(etiquetas[p.index], style: t.cardDetalle),
                subtitle: p == _Paso.foto
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Image.memory(foto!, height: 60),
                      )
                    : Text(switch (p) {
                        _Paso.civil => civil!,
                        _Paso.tel => '+506 ${tel.text}',
                        _Paso.direccion => [
                          direccion.provincia,
                          direccion.canton,
                          direccion.distrito,
                        ].join(', '),
                        _Paso.asiste => fecha.text,
                        _Paso.grupos => grupos.join(', '),
                        _Paso.ministerios => ministerios.join(', '),
                        _ => respuestas[p] == true ? l.memSi : l.memNo,
                      }),
                trailing: AppIcon(
                  AppIcons.flechaDerecha,
                  size: 16,
                  color: t.secundario,
                ),
                onTap: () => ir(p),
              ),
          ],
        );
      default:
        return Row(
          children: [
            for (final valor in [true, false])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: opcion(
                    valor ? 'Y' : 'N',
                    valor ? l.memSi : l.memNo,
                    respuestas[paso] == valor,
                    () {
                      respuestas[paso] = valor;
                      if (!valor && paso == _Paso.recibe) grupos.clear();
                      if (!valor && paso == _Paso.sirve) ministerios.clear();
                    },
                  ),
                ),
              ),
          ],
        );
    }
  }
}
