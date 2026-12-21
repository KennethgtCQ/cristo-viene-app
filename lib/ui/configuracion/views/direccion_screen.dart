import '../../../core/widgets/selector_direccion.dart';
import '../../../data/models/catalogo_membresia.dart';
import '../../../core/widgets/app_carga.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../data/models/familia.dart';
import '../../../data/repositories/familia_repository.dart';
import '../../../l10n/app_localizations.dart';

class DireccionScreen extends StatefulWidget {
  const DireccionScreen({super.key});

  @override
  State<DireccionScreen> createState() => _DireccionScreenState();
}

class _DireccionScreenState extends State<DireccionScreen> {
  DireccionHogar? _dir;

  late Future<CatalogoMembresia> _carga = _cargar();
  bool _guardando = false;

  Future<CatalogoMembresia> _cargar() async {
    final d = await context.read<FamiliaRepository>().direccion();
    final catalogo = await CatalogoMembresia.local;
    _dir = catalogo.resolver(d);
    return catalogo;
  }

  Future<void> _guardar() async {
    if (_dir == null || _guardando) return;
    setState(() => _guardando = true);
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<FamiliaRepository>().guardarDireccion(_dir!);
    } catch (_) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorGuardarGestion)));
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cambioGuardado)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppEncabezado(
              titulo: l10n.direccion,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion/familia'),
            ),
            Expanded(
              child: FutureBuilder<CatalogoMembresia>(
                future: _carga,
                builder: (context, s) {
                  if (s.hasError) {
                    return Center(
                      child: TextButton(
                        onPressed: () => setState(() => _carga = _cargar()),
                        child: Text(l10n.reintentar),
                      ),
                    );
                  }
                  if (!s.hasData) {
                    return const Center(child: AppCarga.pantalla());
                  }
                  return ListView(
                    padding: const EdgeInsets.all(AppSizes.paddingPantalla),
                    children: [
                      SelectorDireccion(
                        catalogo: s.requireData,
                        valor: _dir!,
                        onChanged: (v) => setState(() => _dir = v),
                      ),
                      AppButton(
                        texto: l10n.guardarCambios,
                        cargando: _guardando,
                        onPressed: _dir!.distrito.isEmpty ? null : _guardar,
                      ),
                    ],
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
