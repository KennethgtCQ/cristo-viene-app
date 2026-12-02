import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/datos_ofrenda.dart';
import '../../../core/constants/placeholders.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_imagen.dart';
import '../../../l10n/app_localizations.dart';

class OfrendasScreen extends StatefulWidget {
  const OfrendasScreen({super.key});

  @override
  State<OfrendasScreen> createState() => _OfrendasScreenState();
}

class _OfrendasScreenState extends State<OfrendasScreen> {
  int _iniciativa = 0;
  int _banco = 0;
  int _monto =
      0; // índice en DatosOfrenda.montos; == montos.length significa "Otro"

  late Future<List<List<QueryDocumentSnapshot<Map<String, dynamic>>>>>
  catalogo = cargar();
  bool preparando = false;
  String? operacion;
  String? seleccion;
  final otroMonto = TextEditingController();

  Future<List<List<QueryDocumentSnapshot<Map<String, dynamic>>>>>
  cargar() async {
    return Future.wait(
      ['iniciativas', 'bancosSinpe'].map((nombre) async {
        final datos = await FirebaseFirestore.instance
            .collection(nombre)
            .where('activo', isEqualTo: true)
            .get();
        return datos.docs.toList()..sort(
          (a, b) => ((a.data()['orden'] as num?) ?? 0).compareTo(
            (b.data()['orden'] as num?) ?? 0,
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    otroMonto.dispose();
    super.dispose();
  }

  Future<void> preparar(String iniciativa, String banco) async {
    final monto = _monto < 3
        ? [1000, 2000, 5000][_monto]
        : int.tryParse(otroMonto.text.trim());
    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto en colones.')),
      );
      return;
    }
    final clave = [iniciativa, banco, monto].join('/');
    if (clave != seleccion || operacion == null) {
      seleccion = clave;
      operacion = FirebaseFirestore.instance.collection('ofrendas').doc().id;
    }
    setState(() => preparando = true);
    try {
      final resultado = await FirebaseFunctions.instance
          .httpsCallable('prepararSinpe')
          .call({
            'idIniciativa': iniciativa,
            'idBanco': banco,
            'monto': monto,
            'operacion': operacion,
          });
      if (!mounted) return;
      final sms = resultado.data['sms'] as String;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Mensaje SINPE'),
          content: SelectableText(sms),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(ctx).cerrar),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: sms));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Copiar'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  if (await launchUrl(
                        Uri(
                          scheme: 'sms',
                          query: 'body=${Uri.encodeComponent(sms)}',
                        ),
                      ) &&
                      ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (_) {}
              },
              child: const Text('Abrir SMS'),
            ),
          ],
        ),
      );
      operacion = null;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo preparar la ofrenda. Revisa la conexión y los datos del banco.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => preparando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: catalogo,
      builder: (context, s) {
        if (!s.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).ofrendasTitulo),
            ),
            body: Center(
              child: s.hasError
                  ? TextButton(
                      onPressed: () => setState(() => catalogo = cargar()),
                      child: Text(AppLocalizations.of(context).reintentar),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        }
        return contenido(context, s.data![0], s.data![1]);
      },
    );
  }

  Widget contenido(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> iniciativas,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> bancos,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final montos = [...DatosOfrenda.montos, l10n.otro];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.ofrendasTitulo,
              onAtras: () =>
                  context.canPop() ? context.pop() : context.go('/inicio'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingPantalla,
                  8,
                  AppSizes.paddingPantalla,
                  32,
                ),
                children: [
                  Text(l10n.ofrendasApoyar, style: t.subtitulo),
                  const SizedBox(height: 4),
                  Text(l10n.ofrendasApoyarDescripcion, style: t.subtituloTenue),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                    children: [
                      for (var i = 0; i < iniciativas.length; i++)
                        _Iniciativa(
                          titulo: iniciativas[i].data()['nombre'] ?? '',
                          descripcion:
                              iniciativas[i].data()['descripcion'] ?? '',
                          seleccionada: _iniciativa == i,
                          onTap: () => setState(() => _iniciativa = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.banco, style: t.subtitulo),
                  const SizedBox(height: 10),
                  _Opciones(
                    etiquetas: [
                      for (final b in bancos)
                        b.data()['nombreCorto'] ?? b.data()['nombre'] ?? '',
                    ],
                    seleccionada: _banco,
                    onTap: (i) => setState(() => _banco = i),
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.monto, style: t.subtitulo),
                  const SizedBox(height: 10),
                  _Opciones(
                    etiquetas: montos,
                    seleccionada: _monto,
                    onTap: (i) => setState(() => _monto = i),
                  ),
                  if (_monto == 3)
                    TextField(
                      controller: otroMonto,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Monto en colones',
                      ),
                    ),
                  const SizedBox(height: 28),
                  if (iniciativas.isEmpty || bancos.isEmpty)
                    const Text(
                      'Las ofrendas por SINPE estarán disponibles cuando se publiquen las iniciativas y los bancos.',
                    ),
                  AppButton(
                    texto: l10n.donarAhora,
                    cargando: preparando,
                    onPressed:
                        iniciativas.isEmpty || bancos.isEmpty || preparando
                        ? null
                        : () => preparar(
                            iniciativas[_iniciativa].id,
                            bancos[_banco].id,
                          ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => _DialogoTransferencia(
                          cuentas: [
                            for (final b in bancos)
                              for (final c
                                  in (b.data()['cuentas'] as List? ?? [])
                                      .whereType<Map>())
                                if ((c['iban'] ?? '').toString().isNotEmpty ||
                                    (c['numeroCuenta'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                  CuentaBancaria(
                                    banco: b.data()['nombre'] ?? '',
                                    moneda: c['moneda'] ?? 'CRC',
                                    cuenta: c['numeroCuenta'] ?? '',
                                    cuentaCliente: c['cuentaCliente'] ?? '',
                                    iban: c['iban'] ?? '',
                                  ),
                          ],
                        ),
                      ),
                      child: Text(l10n.otrasFormasDeOfrendar, style: t.enlace),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Iniciativa extends StatelessWidget {
  const _Iniciativa({
    required this.titulo,
    required this.descripcion,
    required this.seleccionada,
    required this.onTap,
  });

  final String titulo;
  final String descripcion;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radio),
      child: Material(
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radio),
              border: seleccionada
                  ? Border.all(color: t.acento, width: 2)
                  : null,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImagen(url: AppPlaceholders.hero),
                const DecoratedBox(
                  decoration: BoxDecoration(color: Color(0x80000000)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (seleccionada)
                        AppIcon(AppIcons.check, size: 18, color: t.acento),
                      const Spacer(),
                      Text(
                        titulo,
                        style: t.cardTitulo.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.lugar.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de opciones tipo píldora (bancos y montos).
class _Opciones extends StatelessWidget {
  const _Opciones({
    required this.etiquetas,
    required this.seleccionada,
    required this.onTap,
  });

  final List<String> etiquetas;
  final int seleccionada;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < etiquetas.length; i++)
          Material(
            color: i == seleccionada ? t.acento : t.tabNoSeleccionada,
            borderRadius: BorderRadius.circular(AppSizes.radioPildora),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radioPildora),
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Text(
                  etiquetas[i],
                  style: i == seleccionada
                      ? t.tab.copyWith(color: t.sobreAcento)
                      : t.tabNoSeleccionadaTexto,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DialogoTransferencia extends StatelessWidget {
  const _DialogoTransferencia({required this.cuentas});
  final List<CuentaBancaria> cuentas;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    return Dialog(
      backgroundColor: t.tarjetaFondo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radio),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.transferencia,
                style: t.subtitulo.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              if (cuentas.isEmpty) const Text('Aún no hay cuentas publicadas.'),
              for (final c in cuentas) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: t.divisor),
                    borderRadius: BorderRadius.circular(AppSizes.radio),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.banco, style: t.cardTitulo),
                      Text(
                        c.moneda == 'CRC' ? l10n.colones : l10n.dolares,
                        style: t.lugar,
                      ),
                      const SizedBox(height: 8),
                      _Fila(etiqueta: l10n.cuentaNumero, valor: c.cuenta),
                      _Fila(
                        etiqueta: l10n.cuentaCliente,
                        valor: c.cuentaCliente,
                      ),
                      _Fila(etiqueta: l10n.cuentaIban, valor: c.iban),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _Fila(
                etiqueta: l10n.beneficiario,
                valor: DatosOfrenda.beneficiario,
              ),
              _Fila(etiqueta: l10n.concepto, valor: DatosOfrenda.concepto),
              const SizedBox(height: 16),
              AppButton(
                texto: l10n.cerrar,
                tipo: AppButtonTipo.cerrar,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(etiqueta, style: t.lugar)),
          Expanded(
            child: Text(
              valor,
              style: t.cardDetalle.copyWith(color: t.principal),
            ),
          ),
        ],
      ),
    );
  }
}
