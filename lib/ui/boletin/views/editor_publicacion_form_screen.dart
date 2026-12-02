import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/editor_publicacion.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/editor_view_model.dart';

class EditorPublicacionFormScreen extends StatefulWidget {
  const EditorPublicacionFormScreen({super.key, required this.args});
  final EditorFormularioArgs args;

  @override
  State<EditorPublicacionFormScreen> createState() =>
      _EditorPublicacionFormScreenState();
}

class _EditorPublicacionFormScreenState
    extends State<EditorPublicacionFormScreen> {
  final _titulo = TextEditingController();
  final _texto = TextEditingController();
  final _imagen = TextEditingController();
  Uint8List? _portadaComprimida;
  bool _procesandoPortada = false;
  String? _categoria;

  PublicacionEditor? get _publicacion => widget.args.publicacion;
  bool get _solicitudCambio => widget.args.solicitudCambio;

  @override
  void initState() {
    super.initState();
    final p = _publicacion;
    _titulo.text = p?.titulo ?? '';
    _texto.text = p?.texto ?? '';
    _imagen.text = p?.imagenPortada ?? '';
    _categoria = p?.categoria;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<EditorViewModel>().cargarCategorias();
      if (!mounted) return;
      final vm = context.read<EditorViewModel>();
      setState(() {
        if (_categoria == null || _categoria!.isEmpty) {
          _categoria = vm.categorias.isNotEmpty
              ? vm.categorias.first.id
              : 'general';
        }
      });
    });
  }

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
    _imagen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final vm = context.watch<EditorViewModel>();
    final categorias = [...vm.categorias];
    if (categorias.isEmpty) {
      categorias.add(
        CategoriaEditor(id: 'general', nombre: l10n.categoriaGeneral),
      );
    }
    if (_categoria != null &&
        !categorias.any((categoria) => categoria.id == _categoria)) {
      categorias.add(CategoriaEditor(id: _categoria!, nombre: _categoria!));
    }
    final puedeEditar =
        _publicacion == null ||
        _publicacion!.estado == 'borrador' ||
        _solicitudCambio;
    final categoriaActual =
        categorias.any((categoria) => categoria.id == _categoria)
        ? _categoria
        : categorias.first.id;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: _solicitudCambio
                  ? l10n.solicitarCambio
                  : l10n.detallesPublicacion,
              onAtras: () =>
                  context.canPop() ? context.pop(false) : context.go('/editor'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  16,
                  AppSizes.paddingPantalla,
                  28,
                ),
                children: [
                  if (!puedeEditar)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(l10n.lecturaEditor, style: t.descripcion),
                    ),
                  AppTextField(
                    hint: l10n.titulo,
                    controller: _titulo,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: categoriaActual,
                    decoration: InputDecoration(
                      labelText: l10n.categoriaBoletin,
                    ),
                    dropdownColor: t.tarjetaFondo,
                    items: [
                      for (final categoria in categorias)
                        DropdownMenuItem(
                          value: categoria.id,
                          child: Text(categoria.nombre),
                        ),
                    ],
                    onChanged: puedeEditar
                        ? (value) => setState(() => _categoria = value)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    hint: l10n.imagenPortadaUrl,
                    controller: _imagen,
                    keyboardType: TextInputType.url,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed:
                        puedeEditar && !_procesandoPortada && !vm.guardando
                        ? _seleccionarPortada
                        : null,
                    icon: _procesandoPortada
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image_outlined),
                    label: Text(l10n.elegirPortada),
                  ),
                  if (_portadaComprimida != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                      child: Image.memory(
                        _portadaComprimida!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ] else if (_imagen.text.startsWith('https://')) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radio),
                      child: Image.network(
                        _imagen.text,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _texto,
                    enabled: puedeEditar,
                    minLines: 10,
                    maxLines: 18,
                    style: t.campo,
                    cursorColor: t.acento,
                    decoration: InputDecoration(
                      hintText: l10n.descripcion,
                      filled: true,
                      fillColor: t.campoFondo,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  if (_publicacion?.motivoRechazo?.isNotEmpty == true) ...[
                    const SizedBox(height: 14),
                    Text(
                      '${l10n.motivoRechazo}: ${_publicacion!.motivoRechazo}',
                      style: t.errorTexto,
                    ),
                  ],
                  const SizedBox(height: 22),
                  if (puedeEditar && _solicitudCambio)
                    AppButton(
                      texto: l10n.solicitarCambio,
                      cargando: vm.guardando,
                      onPressed: _valido(categoriaActual)
                          ? () => _enviarSolicitud(categoriaActual!)
                          : null,
                    )
                  else if (puedeEditar) ...[
                    AppButton(
                      texto: l10n.guardarBorrador,
                      tipo: AppButtonTipo.secundario,
                      cargando: vm.guardando,
                      onPressed: _valido(categoriaActual)
                          ? () => _guardar(categoriaActual!, enviar: false)
                          : null,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      texto: l10n.enviarRevision,
                      cargando: vm.guardando,
                      onPressed: _valido(categoriaActual)
                          ? () => _guardar(categoriaActual!, enviar: true)
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _valido(String? categoria) {
    if (_titulo.text.trim().isEmpty ||
        _texto.text.trim().isEmpty ||
        categoria == null) {
      return false;
    }
    final rawUrl = _imagen.text.trim();
    if (rawUrl.isEmpty) return true;
    final uri = Uri.tryParse(rawUrl);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  Future<void> _seleccionarPortada() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _procesandoPortada = true);
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2000,
        maxHeight: 1600,
        imageQuality: 100,
      );
      if (archivo == null) return;
      final original = await archivo.readAsBytes();
      Uint8List? comprimida;
      for (final calidad in [88, 80, 72, 64, 56]) {
        comprimida = await FlutterImageCompress.compressWithList(
          original,
          minWidth: 1280,
          minHeight: 720,
          quality: calidad,
          format: CompressFormat.jpeg,
        );
        if (comprimida.length <= 500 * 1024) break;
      }
      if (comprimida == null || comprimida.length > 500 * 1024) {
        throw StateError('image-too-large');
      }
      if (!mounted) return;
      setState(() => _portadaComprimida = comprimida);
    } catch (error) {
      if (mounted) {
        _mensaje(
          context,
          error is StateError
              ? l10n.imagenDemasiadoGrande
              : l10n.errorProcesarImagen,
        );
      }
    } finally {
      if (mounted) setState(() => _procesandoPortada = false);
    }
  }

  Future<String> _subirPortadaSiHaceFalta() async {
    final bytes = _portadaComprimida;
    if (bytes == null) return _imagen.text.trim();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Inicia sesión para subir la portada.');
    final referencia = FirebaseStorage.instance.ref().child(
      'boletin/$uid/${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await referencia.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final url = await referencia.getDownloadURL();
    _imagen.text = url;
    _portadaComprimida = null;
    return url;
  }

  Future<void> _guardar(String categoria, {required bool enviar}) async {
    final l10n = AppLocalizations.of(context);
    try {
      final vm = context.read<EditorViewModel>();
      final imagenPortada = await _subirPortadaSiHaceFalta();
      final id = await vm.guardarBorrador(
        id: _publicacion?.id,
        categoria: categoria,
        titulo: _titulo.text,
        texto: _texto.text,
        imagenPortada: imagenPortada,
      );
      if (enviar) await vm.enviarARevision(id);
      if (!mounted) return;
      _mensaje(
        context,
        enviar ? l10n.publicacionEnviada : l10n.publicacionGuardada,
      );
      context.pop(true);
    } catch (_) {
      if (mounted) _mensaje(context, l10n.errorEditor);
    }
  }

  Future<void> _enviarSolicitud(String categoria) async {
    final l10n = AppLocalizations.of(context);
    final original = _publicacion;
    if (original == null) return;
    try {
      final vm = context.read<EditorViewModel>();
      final imagenPortada = await _subirPortadaSiHaceFalta();
      await vm.crearSolicitudCambio(
        idOriginal: original.id,
        categoria: categoria,
        titulo: _titulo.text,
        texto: _texto.text,
        imagenPortada: imagenPortada,
      );
      if (!mounted) return;
      _mensaje(context, l10n.cambioEnRevision);
      context.pop(true);
    } catch (_) {
      if (mounted) _mensaje(context, l10n.errorEditor);
    }
  }
}

void _mensaje(BuildContext context, String texto) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
