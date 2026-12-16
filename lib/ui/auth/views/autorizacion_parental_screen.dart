import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validadores.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/auth_view_model.dart';
import '../widgets/formulario_auth.dart';
import '../widgets/texto_error_auth.dart';

class AutorizacionParentalScreen extends StatefulWidget {
  const AutorizacionParentalScreen({super.key});

  @override
  State<AutorizacionParentalScreen> createState() =>
      _AutorizacionParentalScreenState();
}

class _AutorizacionParentalScreenState
    extends State<AutorizacionParentalScreen> {
  final _correo = TextEditingController();
  final _formulario = GlobalKey<FormState>();
  DateTime? _fecha;

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      initialEntryMode: DatePickerEntryMode.inputOnly,
      firstDate: DateTime(1900),
      lastDate: ahora,
    );
    if (!mounted || fecha == null) return;
    context.read<AuthViewModel>().limpiarError();
    setState(() => _fecha = fecha);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.tokens;
    final auth = context.watch<AuthViewModel>();
    final usuario = auth.usuario;
    if (usuario == null) return const SizedBox.shrink();
    final edad = usuario.requiereEdad;
    final estado = usuario.estadoRegistro;
    final fecha = _fecha;

    return Scaffold(
      body: SafeArea(
        child: FormularioAuth(
          child: Form(
            key: _formulario,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  edad ? l10n.fechaNacimiento : l10n.registroAutorizacion,
                  style: t.titulo,
                ),
                const SizedBox(height: 12),
                Text(switch (estado) {
                  _ when edad => l10n.registroExplicaEdad,
                  'correo' => l10n.registroEsperaCorreo,
                  'revision' => l10n.registroEsperaRevision,
                  'rechazado' => l10n.registroRechazado,
                  _ => l10n.registroExplicaAutorizacion,
                }),
                if (estado == 'correo') ...[
                  const SizedBox(height: 8),
                  SelectableText(usuario.correoElectronico),
                ],
                const SizedBox(height: 20),
                if (edad) ...[
                  OutlinedButton.icon(
                    onPressed: auth.cargando ? null : _elegirFecha,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      fecha == null
                          ? l10n.fechaNacimiento
                          : DateFormat.yMMMMd(l10n.localeName).format(fecha),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    texto: l10n.continuar,
                    cargando: auth.cargando,
                    onPressed: fecha == null
                        ? null
                        : () => auth.registrarEdad(fecha),
                  ),
                ] else ...[
                  if (estado != 'revision') ...[
                    AppTextField(
                      hint: l10n.registroCorreoResponsable,
                      controller: _correo,
                      mostrarEtiqueta: true,
                      keyboardType: TextInputType.emailAddress,
                      validator: (valor) => esCorreoValido(valor ?? '')
                          ? null
                          : l10n.registroCorreoDistinto,
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      texto: estado == 'correo'
                          ? l10n.registroReenviar
                          : l10n.registroEnviar,
                      cargando: auth.cargando,
                      onPressed: () {
                        if (_formulario.currentState!.validate()) {
                          auth.enviarAutorizacionParental(_correo.text);
                        }
                      },
                    ),
                  ],
                  TextButton(
                    onPressed: auth.cargando ? null : auth.consultarRegistro,
                    child: Text(l10n.registroConsultar),
                  ),
                ],
                if (auth.error != null)
                  Text(textoErrorAuth(l10n, auth.error!), style: t.errorTexto),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => context.push('/legal/privacidad'),
                      child: Text(l10n.legalPoliticasTitulo),
                    ),
                    TextButton(
                      onPressed: auth.cargando ? null : auth.logout,
                      child: Text(l10n.panelSalir),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
