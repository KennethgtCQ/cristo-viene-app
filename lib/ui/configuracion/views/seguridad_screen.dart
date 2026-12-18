import '../../../core/widgets/app_carga.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_encabezado.dart';
import '../../../l10n/app_localizations.dart';
import '../../perfil/widgets/fila_perfil.dart';

class SeguridadScreen extends StatefulWidget {
  const SeguridadScreen({super.key});

  @override
  State<SeguridadScreen> createState() => _SeguridadScreenState();
}

class _SeguridadScreenState extends State<SeguridadScreen> {
  late final factores = FirebaseAuth.instance.currentUser?.multiFactor
      .getEnrolledFactors();
  void _verSesiones() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final consulta = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('sesiones')
        .orderBy('ultimaActividad', descending: true)
        .get();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).sesionesActivas),
        content: SizedBox(
          width: 400,
          child: FutureBuilder(
            future: consulta,
            builder: (ctx, s) {
              if (s.hasError) {
                return Text(AppLocalizations.of(ctx).errorCargarGestion);
              }
              if (!s.hasData) return const AppCarga();
              if (s.data!.docs.isEmpty) {
                return const Text('Todavía no hay sesiones registradas.');
              }
              return ListView(
                shrinkWrap: true,
                children: [
                  for (final d in s.data!.docs)
                    ListTile(
                      title: Text(
                        d.data()['deviceInfo']?['plataforma']?.toString() ??
                            'Dispositivo',
                      ),
                      subtitle: Text(
                        (d.data()['ultimaActividad'] as Timestamp?)
                                ?.toDate()
                                .toLocal()
                                .toString()
                                .split('.')
                                .first ??
                            '',
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx).cerrar),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppEncabezado(
              titulo: l10n.seguridad,
              onAtras: () => context.canPop()
                  ? context.pop()
                  : context.go('/configuracion'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingPantalla,
                8,
                AppSizes.paddingPantalla,
                16,
              ),
              child: Text(l10n.administraSeguridad, style: t.subtituloTenue),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingPantalla,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: t.campoFondo,
                  borderRadius: BorderRadius.circular(AppSizes.radio),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    FilaPerfil(
                      etiqueta: l10n.cambiarContrasenaLabel,
                      valor: l10n.cambiarContrasenaDesc,
                      onTap: () => context.push('/recuperar'),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: t.divisor, width: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.dosPasosLabel,
                                  style: t.cardTitulo.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(l10n.dosPasosDesc, style: t.cardDetalle),
                              ],
                            ),
                          ),
                          FutureBuilder(
                            future: factores,
                            builder: (context, s) => Switch(
                              value: s.data?.isNotEmpty ?? false,
                              onChanged: null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilaPerfil(
                      mostrarSeparador: false,
                      etiqueta: l10n.sesionesActivas,
                      valor: l10n.sesionesActivasDesc,
                      onTap: _verSesiones,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
