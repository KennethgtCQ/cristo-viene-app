import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @panelFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get panelFinanzas;

  /// No description provided for @panelRevision.
  ///
  /// In es, this message translates to:
  /// **'Publicaciones en revisión'**
  String get panelRevision;

  /// No description provided for @panelCuenta.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get panelCuenta;

  /// No description provided for @panelRol.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get panelRol;

  /// No description provided for @panelActiva.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get panelActiva;

  /// No description provided for @panelTu.
  ///
  /// In es, this message translates to:
  /// **'Tú'**
  String get panelTu;

  /// No description provided for @panelSalir.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get panelSalir;

  /// No description provided for @registroAutorizacion.
  ///
  /// In es, this message translates to:
  /// **'Autorización del responsable'**
  String get registroAutorizacion;

  /// No description provided for @registroAutorizaciones.
  ///
  /// In es, this message translates to:
  /// **'Autorizaciones de registro'**
  String get registroAutorizaciones;

  /// No description provided for @registroEdadMinima.
  ///
  /// In es, this message translates to:
  /// **'Debes tener al menos 13 años para registrarte.'**
  String get registroEdadMinima;

  /// No description provided for @registroExplicaEdad.
  ///
  /// In es, this message translates to:
  /// **'Usamos tu fecha de nacimiento para comprobar la edad mínima y saber si tu madre, padre o representante legal debe autorizar tu registro.'**
  String get registroExplicaEdad;

  /// No description provided for @registroExplicaAutorizacion.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el correo de tu madre, padre o representante legal. Le enviaremos una solicitud para que decida si autoriza tu registro.'**
  String get registroExplicaAutorizacion;

  /// No description provided for @registroCorreoResponsable.
  ///
  /// In es, this message translates to:
  /// **'Correo del responsable'**
  String get registroCorreoResponsable;

  /// No description provided for @registroCorreoDistinto.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido, diferente al de tu cuenta.'**
  String get registroCorreoDistinto;

  /// No description provided for @registroEnviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar solicitud'**
  String get registroEnviar;

  /// No description provided for @registroReenviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar un enlace nuevo'**
  String get registroReenviar;

  /// No description provided for @registroConsultar.
  ///
  /// In es, this message translates to:
  /// **'Consultar estado'**
  String get registroConsultar;

  /// No description provided for @registroEsperaCorreo.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está pendiente. Pide a tu responsable que revise su correo y comparte con esa persona el correo de tu cuenta que aparece abajo. Lo necesitará para responder.'**
  String get registroEsperaCorreo;

  /// No description provided for @registroEsperaRevision.
  ///
  /// In es, this message translates to:
  /// **'La iglesia recibió la autorización. Tu cuenta se activará cuando confirme que la persona puede representarte y apruebe el registro.'**
  String get registroEsperaRevision;

  /// No description provided for @registroRechazado.
  ///
  /// In es, this message translates to:
  /// **'Tu solicitud fue rechazada y tu cuenta sigue pendiente. Puedes enviar otra solicitud a tu responsable.'**
  String get registroRechazado;

  /// No description provided for @registroRevisionFecha.
  ///
  /// In es, this message translates to:
  /// **'Para corregir esta fecha, escribe a admin@cristovienecr.com.'**
  String get registroRevisionFecha;

  /// No description provided for @registroVerificarResponsable.
  ///
  /// In es, this message translates to:
  /// **'Verificar al responsable'**
  String get registroVerificarResponsable;

  /// No description provided for @registroVerificarInstruccion.
  ///
  /// In es, this message translates to:
  /// **'Aprueba solo después de confirmar que esta persona es la madre, el padre o el representante legal. Registra cómo lo comprobaste.'**
  String get registroVerificarInstruccion;

  /// No description provided for @registroAprobarPresencial.
  ///
  /// In es, this message translates to:
  /// **'Aprobar tras verificar en persona'**
  String get registroAprobarPresencial;

  /// No description provided for @registroAprobarContacto.
  ///
  /// In es, this message translates to:
  /// **'Aprobar tras verificar por contacto conocido'**
  String get registroAprobarContacto;

  /// No description provided for @registroSinAutorizaciones.
  ///
  /// In es, this message translates to:
  /// **'No hay autorizaciones pendientes de revisión.'**
  String get registroSinAutorizaciones;

  /// No description provided for @registroErrorRevision.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la decisión. Actualiza la lista y vuelve a intentarlo.'**
  String get registroErrorRevision;

  /// No description provided for @panelAutor.
  ///
  /// In es, this message translates to:
  /// **'Enviada por {autor}'**
  String panelAutor(String autor);

  /// No description provided for @meGustaContenido.
  ///
  /// In es, this message translates to:
  /// **'Me gusta'**
  String get meGustaContenido;

  /// No description provided for @orarContenido.
  ///
  /// In es, this message translates to:
  /// **'Orar'**
  String get orarContenido;

  /// No description provided for @comentariosContenido.
  ///
  /// In es, this message translates to:
  /// **'Comentarios'**
  String get comentariosContenido;

  /// No description provided for @sinComentariosContenido.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay comentarios.'**
  String get sinComentariosContenido;

  /// No description provided for @escribeComentario.
  ///
  /// In es, this message translates to:
  /// **'Escribe un comentario'**
  String get escribeComentario;

  /// No description provided for @navInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// No description provided for @navEventos.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get navEventos;

  /// No description provided for @navPredicas.
  ///
  /// In es, this message translates to:
  /// **'Prédicas'**
  String get navPredicas;

  /// No description provided for @navMinisterios.
  ///
  /// In es, this message translates to:
  /// **'Ministerios'**
  String get navMinisterios;

  /// No description provided for @navMas.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get navMas;

  /// No description provided for @proximamente.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get proximamente;

  /// No description provided for @adminPanel.
  ///
  /// In es, this message translates to:
  /// **'Panel de administración'**
  String get adminPanel;

  /// No description provided for @bienvenidaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a la comunidad de Cristo Viene'**
  String get bienvenidaTitulo;

  /// No description provided for @bienvenidaSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Conectando personas, compartiendo el evangelio y sirviendo a nuestra comunidad.'**
  String get bienvenidaSubtitulo;

  /// No description provided for @empezar.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get empezar;

  /// No description provided for @iniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get iniciarSesion;

  /// No description provided for @sinCuentaPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Aún no tienes cuenta?'**
  String get sinCuentaPregunta;

  /// No description provided for @crearCuentaLink.
  ///
  /// In es, this message translates to:
  /// **'Crear Cuenta'**
  String get crearCuentaLink;

  /// No description provided for @correoElectronico.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correoElectronico;

  /// No description provided for @mostrarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get mostrarContrasena;

  /// No description provided for @ocultarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get ocultarContrasena;

  /// No description provided for @contrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// No description provided for @olvidasteContrasena.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get olvidasteContrasena;

  /// No description provided for @ingresar.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get ingresar;

  /// No description provided for @oContinuarCon.
  ///
  /// In es, this message translates to:
  /// **'O Continuar Con'**
  String get oContinuarCon;

  /// No description provided for @google.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get google;

  /// No description provided for @apple.
  ///
  /// In es, this message translates to:
  /// **'Apple'**
  String get apple;

  /// No description provided for @crearCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear Cuenta'**
  String get crearCuenta;

  /// No description provided for @yaTienesCuenta.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get yaTienesCuenta;

  /// No description provided for @iniciarSesionLink.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get iniciarSesionLink;

  /// No description provided for @confirmarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmarContrasena;

  /// No description provided for @registrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar'**
  String get registrar;

  /// No description provided for @olvideContrasena.
  ///
  /// In es, this message translates to:
  /// **'Olvidé mi contraseña'**
  String get olvideContrasena;

  /// No description provided for @olvideContrasenaDesc.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el correo electrónico asociado a tu cuenta'**
  String get olvideContrasenaDesc;

  /// No description provided for @enviarCodigo.
  ///
  /// In es, this message translates to:
  /// **'Enviar Código'**
  String get enviarCodigo;

  /// No description provided for @codigoVerificacion.
  ///
  /// In es, this message translates to:
  /// **'Código de verificación'**
  String get codigoVerificacion;

  /// No description provided for @codigoVerificacionDesc.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el código que recibiste para verificar tu identidad'**
  String get codigoVerificacionDesc;

  /// No description provided for @validar.
  ///
  /// In es, this message translates to:
  /// **'Validar'**
  String get validar;

  /// No description provided for @noRecibisteCodigo.
  ///
  /// In es, this message translates to:
  /// **'¿No recibiste el código?'**
  String get noRecibisteCodigo;

  /// No description provided for @reenviar.
  ///
  /// In es, this message translates to:
  /// **'Reenviar'**
  String get reenviar;

  /// No description provided for @codigoReenviado.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un nuevo código.'**
  String get codigoReenviado;

  /// No description provided for @cambiarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get cambiarContrasena;

  /// No description provided for @cambiarContrasenaDesc.
  ///
  /// In es, this message translates to:
  /// **'Crea una contraseña segura que puedas recordar'**
  String get cambiarContrasenaDesc;

  /// No description provided for @nuevaContrasena.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get nuevaContrasena;

  /// No description provided for @confirmarNuevaContrasena.
  ///
  /// In es, this message translates to:
  /// **'Confirmar nueva contraseña'**
  String get confirmarNuevaContrasena;

  /// No description provided for @continuar.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continuar;

  /// No description provided for @contrasenaActualizada.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña fue actualizada. Inicia sesión.'**
  String get contrasenaActualizada;

  /// No description provided for @completarPerfilTitulo.
  ///
  /// In es, this message translates to:
  /// **'Completa tu perfil'**
  String get completarPerfilTitulo;

  /// No description provided for @completarPerfilDesc.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos unos datos para terminar de crear tu cuenta.'**
  String get completarPerfilDesc;

  /// No description provided for @nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombre;

  /// No description provided for @primerApellido.
  ///
  /// In es, this message translates to:
  /// **'Primer apellido'**
  String get primerApellido;

  /// No description provided for @segundoApellido.
  ///
  /// In es, this message translates to:
  /// **'Segundo apellido (opcional)'**
  String get segundoApellido;

  /// No description provided for @genero.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get genero;

  /// No description provided for @hombre.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get hombre;

  /// No description provided for @mujer.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get mujer;

  /// No description provided for @fechaNacimiento.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get fechaNacimiento;

  /// No description provided for @accesoDenegadoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Acceso restringido'**
  String get accesoDenegadoTitulo;

  /// No description provided for @accesoDenegadoDesc.
  ///
  /// In es, this message translates to:
  /// **'La versión web es solo para administradores. Usa la aplicación móvil.'**
  String get accesoDenegadoDesc;

  /// No description provided for @cerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get cerrarSesion;

  /// No description provided for @legalTerminosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get legalTerminosTitulo;

  /// No description provided for @legalPoliticasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Políticas de privacidad'**
  String get legalPoliticasTitulo;

  /// No description provided for @legalTerminosEncabezado.
  ///
  /// In es, this message translates to:
  /// **'Nuestros términos'**
  String get legalTerminosEncabezado;

  /// No description provided for @legalPoliticasEncabezado.
  ///
  /// In es, this message translates to:
  /// **'Nuestras políticas'**
  String get legalPoliticasEncabezado;

  /// No description provided for @legalUltimaActualizacion.
  ///
  /// In es, this message translates to:
  /// **'Última actualización: {fecha}'**
  String legalUltimaActualizacion(DateTime fecha);

  /// No description provided for @errLegal.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar el documento.'**
  String get errLegal;

  /// No description provided for @reintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// No description provided for @errCampoRequerido.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio'**
  String get errCampoRequerido;

  /// No description provided for @errCorreoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido'**
  String get errCorreoInvalido;

  /// No description provided for @errContrasenaDebil.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres, con letras y números'**
  String get errContrasenaDebil;

  /// No description provided for @errContrasenasNoCoinciden.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get errContrasenasNoCoinciden;

  /// No description provided for @errCodigoIncompleto.
  ///
  /// In es, this message translates to:
  /// **'Ingresa los 6 dígitos'**
  String get errCodigoIncompleto;

  /// No description provided for @errGenero.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu género'**
  String get errGenero;

  /// No description provided for @errFechaNacimiento.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu fecha de nacimiento'**
  String get errFechaNacimiento;

  /// No description provided for @errCredenciales.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo y contraseña. Si creaste tu cuenta con Google o Apple, usa el botón de ese proveedor para iniciar sesión.'**
  String get errCredenciales;

  /// No description provided for @errCodigoInvalido.
  ///
  /// In es, this message translates to:
  /// **'El código es incorrecto'**
  String get errCodigoInvalido;

  /// No description provided for @errCodigoExpirado.
  ///
  /// In es, this message translates to:
  /// **'El código expiró. Solicita uno nuevo'**
  String get errCodigoExpirado;

  /// No description provided for @errDemasiadosIntentos.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Intenta más tarde'**
  String get errDemasiadosIntentos;

  /// No description provided for @errSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet'**
  String get errSinConexion;

  /// No description provided for @errNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'No disponible por ahora'**
  String get errNoDisponible;

  /// No description provided for @errRegistro.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar el registro'**
  String get errRegistro;

  /// No description provided for @errDesconocido.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error. Intenta de nuevo'**
  String get errDesconocido;

  /// No description provided for @holaNombre.
  ///
  /// In es, this message translates to:
  /// **'¡Hola, {nombre}!'**
  String holaNombre(String nombre);

  /// No description provided for @esUnGustoTenerteAqui.
  ///
  /// In es, this message translates to:
  /// **'Es un gusto tenerte aquí'**
  String get esUnGustoTenerteAqui;

  /// No description provided for @unaIglesiaUnaFamilia.
  ///
  /// In es, this message translates to:
  /// **'Una iglesia, una sola familia'**
  String get unaIglesiaUnaFamilia;

  /// No description provided for @heroDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Conectando personas, compartiendo el evangelio y sirviendo a nuestra comunidad.'**
  String get heroDescripcion;

  /// No description provided for @accesoBiblia.
  ///
  /// In es, this message translates to:
  /// **'Biblia'**
  String get accesoBiblia;

  /// No description provided for @accesoBoletin.
  ///
  /// In es, this message translates to:
  /// **'Boletín'**
  String get accesoBoletin;

  /// No description provided for @accesoOfrendar.
  ///
  /// In es, this message translates to:
  /// **'Ofrendar'**
  String get accesoOfrendar;

  /// No description provided for @accesoOraciones.
  ///
  /// In es, this message translates to:
  /// **'Oraciones'**
  String get accesoOraciones;

  /// No description provided for @proximoEvento.
  ///
  /// In es, this message translates to:
  /// **'Próximo evento'**
  String get proximoEvento;

  /// No description provided for @noticias.
  ///
  /// In es, this message translates to:
  /// **'Novedades'**
  String get noticias;

  /// No description provided for @buscar.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get buscar;

  /// No description provided for @proximos.
  ///
  /// In es, this message translates to:
  /// **'Próximos'**
  String get proximos;

  /// No description provided for @pasados.
  ///
  /// In es, this message translates to:
  /// **'Pasados'**
  String get pasados;

  /// No description provided for @predicaAbrirSoundCloud.
  ///
  /// In es, this message translates to:
  /// **'Abre en SoundCloud'**
  String get predicaAbrirSoundCloud;

  /// No description provided for @predicaFuenteSoundCloud.
  ///
  /// In es, this message translates to:
  /// **'Fuente: SoundCloud'**
  String get predicaFuenteSoundCloud;

  /// No description provided for @predicaErrorSoundCloud.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir SoundCloud.'**
  String get predicaErrorSoundCloud;

  /// No description provided for @serie.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get serie;

  /// No description provided for @minutos.
  ///
  /// In es, this message translates to:
  /// **'{n} min'**
  String minutos(int n);

  /// No description provided for @categoriaDiscipulado.
  ///
  /// In es, this message translates to:
  /// **'Discipulado'**
  String get categoriaDiscipulado;

  /// No description provided for @categoriaNuevasGeneraciones.
  ///
  /// In es, this message translates to:
  /// **'Nuevas generaciones'**
  String get categoriaNuevasGeneraciones;

  /// No description provided for @sobreEsteMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Sobre este ministerio'**
  String get sobreEsteMinisterio;

  /// No description provided for @ministerioEdades.
  ///
  /// In es, this message translates to:
  /// **'Edades'**
  String get ministerioEdades;

  /// No description provided for @ministerioReuniones.
  ///
  /// In es, this message translates to:
  /// **'Reuniones'**
  String get ministerioReuniones;

  /// No description provided for @ministerioLugar.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get ministerioLugar;

  /// No description provided for @unirme.
  ///
  /// In es, this message translates to:
  /// **'Unirme'**
  String get unirme;

  /// No description provided for @proximosEventos.
  ///
  /// In es, this message translates to:
  /// **'Próximos eventos'**
  String get proximosEventos;

  /// No description provided for @loMasReciente.
  ///
  /// In es, this message translates to:
  /// **'Lo más reciente'**
  String get loMasReciente;

  /// No description provided for @peticionesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Peticiones de oración'**
  String get peticionesTitulo;

  /// No description provided for @peticionesDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Únete en oración por las necesidades de nuestra comunidad. Dios escucha cada petición.'**
  String get peticionesDescripcion;

  /// No description provided for @agregarPeticion.
  ///
  /// In es, this message translates to:
  /// **'Agregar petición'**
  String get agregarPeticion;

  /// No description provided for @misPeticionesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Mis peticiones de oración'**
  String get misPeticionesTitulo;

  /// No description provided for @misPeticionesDescripcion.
  ///
  /// In es, this message translates to:
  /// **'A los 14 días archivamos tu petición y eliminamos sus comentarios y respuestas. Un año después eliminamos la petición.'**
  String get misPeticionesDescripcion;

  /// No description provided for @activas.
  ///
  /// In es, this message translates to:
  /// **'Activas'**
  String get activas;

  /// No description provided for @inactivas.
  ///
  /// In es, this message translates to:
  /// **'Archivadas'**
  String get inactivas;

  /// No description provided for @solicitudOracion.
  ///
  /// In es, this message translates to:
  /// **'Solicitud de oración'**
  String get solicitudOracion;

  /// No description provided for @solicitudOracionDescripcion.
  ///
  /// In es, this message translates to:
  /// **'¿Tienes una petición especial? Nos encantaría orar por ti'**
  String get solicitudOracionDescripcion;

  /// No description provided for @publicarAnonima.
  ///
  /// In es, this message translates to:
  /// **'Publicar de forma anónima'**
  String get publicarAnonima;

  /// No description provided for @tuPeticion.
  ///
  /// In es, this message translates to:
  /// **'Tu petición de oración'**
  String get tuPeticion;

  /// No description provided for @anonimo.
  ///
  /// In es, this message translates to:
  /// **'Anónimo'**
  String get anonimo;

  /// No description provided for @enviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get enviar;

  /// No description provided for @peticionEnviada.
  ///
  /// In es, this message translates to:
  /// **'Tu petición fue enviada.'**
  String get peticionEnviada;

  /// No description provided for @notificacionesSinLeer.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones sin leer'**
  String get notificacionesSinLeer;

  /// No description provided for @notificacionesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificacionesTitulo;

  /// No description provided for @filtroTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filtroTodas;

  /// No description provided for @filtroEventos.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get filtroEventos;

  /// No description provided for @filtroAnuncios.
  ///
  /// In es, this message translates to:
  /// **'Anuncios'**
  String get filtroAnuncios;

  /// No description provided for @filtroMinisterios.
  ///
  /// In es, this message translates to:
  /// **'Ministerios'**
  String get filtroMinisterios;

  /// No description provided for @ofrendasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ofrendas'**
  String get ofrendasTitulo;

  /// No description provided for @ofrendasApoyar.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te gustaría apoyar?'**
  String get ofrendasApoyar;

  /// No description provided for @ofrendasApoyarDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una iniciativa de la iglesia.'**
  String get ofrendasApoyarDescripcion;

  /// No description provided for @ofrendaBuenSamaritano.
  ///
  /// In es, this message translates to:
  /// **'Buen Samaritano'**
  String get ofrendaBuenSamaritano;

  /// No description provided for @ofrendaBuenSamaritanoDesc.
  ///
  /// In es, this message translates to:
  /// **'Apoyando a las familias que más lo necesitan.'**
  String get ofrendaBuenSamaritanoDesc;

  /// No description provided for @ofrendaCasaNueva.
  ///
  /// In es, this message translates to:
  /// **'Casa Nueva'**
  String get ofrendaCasaNueva;

  /// No description provided for @ofrendaCasaNuevaDesc.
  ///
  /// In es, this message translates to:
  /// **'Ayuda a construir nuestro nuevo templo.'**
  String get ofrendaCasaNuevaDesc;

  /// No description provided for @ofrendaMisiones.
  ///
  /// In es, this message translates to:
  /// **'Misiones'**
  String get ofrendaMisiones;

  /// No description provided for @ofrendaMisionesDesc.
  ///
  /// In es, this message translates to:
  /// **'Haz que el mensaje de redención llegue más allá de las fronteras.'**
  String get ofrendaMisionesDesc;

  /// No description provided for @ofrendaOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get ofrendaOtro;

  /// No description provided for @ofrendaOtroDesc.
  ///
  /// In es, this message translates to:
  /// **'Colaboras con el mantenimiento del templo y/o cualquiera de las otras causas.'**
  String get ofrendaOtroDesc;

  /// No description provided for @banco.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get banco;

  /// No description provided for @monto.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get monto;

  /// No description provided for @otro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get otro;

  /// No description provided for @donarAhora.
  ///
  /// In es, this message translates to:
  /// **'Donar ahora'**
  String get donarAhora;

  /// No description provided for @otrasFormasDeOfrendar.
  ///
  /// In es, this message translates to:
  /// **'Otras formas de ofrendar'**
  String get otrasFormasDeOfrendar;

  /// No description provided for @transferencia.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get transferencia;

  /// No description provided for @cuentaNumero.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get cuentaNumero;

  /// No description provided for @cuentaCliente.
  ///
  /// In es, this message translates to:
  /// **'Cuenta cliente'**
  String get cuentaCliente;

  /// No description provided for @cuentaIban.
  ///
  /// In es, this message translates to:
  /// **'Cuenta IBAN'**
  String get cuentaIban;

  /// No description provided for @concepto.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get concepto;

  /// No description provided for @beneficiario.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get beneficiario;

  /// No description provided for @colones.
  ///
  /// In es, this message translates to:
  /// **'Colones'**
  String get colones;

  /// No description provided for @dolares.
  ///
  /// In es, this message translates to:
  /// **'Dólares'**
  String get dolares;

  /// No description provided for @cerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get cerrar;

  /// No description provided for @libros.
  ///
  /// In es, this message translates to:
  /// **'Libros'**
  String get libros;

  /// No description provided for @sinContenido.
  ///
  /// In es, this message translates to:
  /// **'Por ahora no hay contenido.'**
  String get sinContenido;

  /// No description provided for @miPerfil.
  ///
  /// In es, this message translates to:
  /// **'Mi perfil'**
  String get miPerfil;

  /// No description provided for @misPeticionesOracion.
  ///
  /// In es, this message translates to:
  /// **'Mis peticiones de oración'**
  String get misPeticionesOracion;

  /// No description provided for @configuracion.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get configuracion;

  /// No description provided for @ayuda.
  ///
  /// In es, this message translates to:
  /// **'Ayuda'**
  String get ayuda;

  /// No description provided for @informacionApp.
  ///
  /// In es, this message translates to:
  /// **'Información de la aplicación'**
  String get informacionApp;

  /// No description provided for @otrasOpciones.
  ///
  /// In es, this message translates to:
  /// **'Otras opciones'**
  String get otrasOpciones;

  /// No description provided for @editarFoto.
  ///
  /// In es, this message translates to:
  /// **'Editar foto'**
  String get editarFoto;

  /// No description provided for @seleccionarGaleria.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar de la galería'**
  String get seleccionarGaleria;

  /// No description provided for @tomarFoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get tomarFoto;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @guardarCambios.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get guardarCambios;

  /// No description provided for @cambiarNombreVisible.
  ///
  /// In es, this message translates to:
  /// **'Cambiar nombre'**
  String get cambiarNombreVisible;

  /// No description provided for @cambiarCorreo.
  ///
  /// In es, this message translates to:
  /// **'Cambiar correo electrónico'**
  String get cambiarCorreo;

  /// No description provided for @cambiarTelefono.
  ///
  /// In es, this message translates to:
  /// **'Cambiar número telefónico'**
  String get cambiarTelefono;

  /// No description provided for @cambiarFechaNacimiento.
  ///
  /// In es, this message translates to:
  /// **'Cambiar fecha de nacimiento'**
  String get cambiarFechaNacimiento;

  /// No description provided for @seleccionarGenero.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar género'**
  String get seleccionarGenero;

  /// No description provided for @nombreVisible.
  ///
  /// In es, this message translates to:
  /// **'Nombre visible'**
  String get nombreVisible;

  /// No description provided for @correoElectronicoLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get correoElectronicoLabel;

  /// No description provided for @telefonoLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get telefonoLabel;

  /// No description provided for @fechaNacimientoLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get fechaNacimientoLabel;

  /// No description provided for @generoLabel.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get generoLabel;

  /// No description provided for @nombreSePuedeCambiar.
  ///
  /// In es, this message translates to:
  /// **'El nombre se puede cambiar únicamente 2 veces'**
  String get nombreSePuedeCambiar;

  /// No description provided for @cerrarSesionTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas cerrar sesión?'**
  String get cerrarSesionTitulo;

  /// No description provided for @cerrarSesionDesc.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión se cerrará en este dispositivo. Podrás volver a iniciar sesión cuando lo desees.'**
  String get cerrarSesionDesc;

  /// No description provided for @aceptar.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get aceptar;

  /// No description provided for @informacion.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get informacion;

  /// No description provided for @politicasPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Políticas de privacidad'**
  String get politicasPrivacidad;

  /// No description provided for @terminosCondiciones.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get terminosCondiciones;

  /// No description provided for @cambioGuardado.
  ///
  /// In es, this message translates to:
  /// **'Cambio guardado correctamente.'**
  String get cambioGuardado;

  /// No description provided for @sinFotoUrl.
  ///
  /// In es, this message translates to:
  /// **'Sin foto de perfil'**
  String get sinFotoUrl;

  /// No description provided for @editarPerfil.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editarPerfil;

  /// No description provided for @notificaciones.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificaciones;

  /// No description provided for @seguridad.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get seguridad;

  /// No description provided for @idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @apariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get apariencia;

  /// No description provided for @informacionFamiliar.
  ///
  /// In es, this message translates to:
  /// **'Información Familiar'**
  String get informacionFamiliar;

  /// No description provided for @notifGenerales.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones generales'**
  String get notifGenerales;

  /// No description provided for @notifGeneralesDesc.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios, anuncios y novedades de la iglesia.'**
  String get notifGeneralesDesc;

  /// No description provided for @notifEventos.
  ///
  /// In es, this message translates to:
  /// **'Eventos y actividades'**
  String get notifEventos;

  /// No description provided for @notifEventosDesc.
  ///
  /// In es, this message translates to:
  /// **'Reuniones, ministerios y eventos especiales.'**
  String get notifEventosDesc;

  /// No description provided for @notifNoticias.
  ///
  /// In es, this message translates to:
  /// **'Noticias y contenido'**
  String get notifNoticias;

  /// No description provided for @notifNoticiasDesc.
  ///
  /// In es, this message translates to:
  /// **'Artículos, versículo del día y publicaciones.'**
  String get notifNoticiasDesc;

  /// No description provided for @eligeNotificaciones.
  ///
  /// In es, this message translates to:
  /// **'Elige qué notificaciones quieres recibir y cómo quieres recibirlas.'**
  String get eligeNotificaciones;

  /// No description provided for @administraSeguridad.
  ///
  /// In es, this message translates to:
  /// **'Administra la seguridad de tu cuenta.'**
  String get administraSeguridad;

  /// No description provided for @cambiarContrasenaLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get cambiarContrasenaLabel;

  /// No description provided for @dosPasosLabel.
  ///
  /// In es, this message translates to:
  /// **'Autenticación en dos pasos'**
  String get dosPasosLabel;

  /// No description provided for @dosPasosDesc.
  ///
  /// In es, this message translates to:
  /// **'Añade una capa extra de seguridad'**
  String get dosPasosDesc;

  /// No description provided for @sesionesActivas.
  ///
  /// In es, this message translates to:
  /// **'Sesiones activas'**
  String get sesionesActivas;

  /// No description provided for @sesionesActivasDesc.
  ///
  /// In es, this message translates to:
  /// **'Revisa los dispositivos donde iniciaste sesión.'**
  String get sesionesActivasDesc;

  /// No description provided for @seleccionaIdioma.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el idioma de la aplicación.'**
  String get seleccionaIdioma;

  /// No description provided for @espanol.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get espanol;

  /// No description provided for @ingles.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get ingles;

  /// No description provided for @personalizaApariencia.
  ///
  /// In es, this message translates to:
  /// **'Personaliza el aspecto de la aplicación.'**
  String get personalizaApariencia;

  /// No description provided for @tema.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get tema;

  /// No description provided for @claro.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get claro;

  /// No description provided for @oscuro.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get oscuro;

  /// No description provided for @sistema.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get sistema;

  /// No description provided for @coloresAcento.
  ///
  /// In es, this message translates to:
  /// **'Colores de acento'**
  String get coloresAcento;

  /// No description provided for @coloresAcentoDesc.
  ///
  /// In es, this message translates to:
  /// **'Elige el color principal para elementos activos'**
  String get coloresAcentoDesc;

  /// No description provided for @tamanoTexto.
  ///
  /// In es, this message translates to:
  /// **'Tamaño de texto'**
  String get tamanoTexto;

  /// No description provided for @tamanoTextoDesc.
  ///
  /// In es, this message translates to:
  /// **'Ajusta el tamaño del texto en la app'**
  String get tamanoTextoDesc;

  /// No description provided for @pequeno.
  ///
  /// In es, this message translates to:
  /// **'Pequeño'**
  String get pequeno;

  /// No description provided for @normal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @grande.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get grande;

  /// No description provided for @gestionaFamilia.
  ///
  /// In es, this message translates to:
  /// **'Gestiona la información de tu familia'**
  String get gestionaFamilia;

  /// No description provided for @miembrosFamilia.
  ///
  /// In es, this message translates to:
  /// **'Miembros de la familia'**
  String get miembrosFamilia;

  /// No description provided for @miembrosFamiliaDesc.
  ///
  /// In es, this message translates to:
  /// **'Ver, agregar y editar la información de los miembros'**
  String get miembrosFamiliaDesc;

  /// No description provided for @direccion.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get direccion;

  /// No description provided for @direccionDesc.
  ///
  /// In es, this message translates to:
  /// **'La dirección de tu hogar'**
  String get direccionDesc;

  /// No description provided for @contactoEmergencia.
  ///
  /// In es, this message translates to:
  /// **'Contacto de emergencia'**
  String get contactoEmergencia;

  /// No description provided for @contactoEmergenciaDesc.
  ///
  /// In es, this message translates to:
  /// **'Información de contacto en caso de emergencia'**
  String get contactoEmergenciaDesc;

  /// No description provided for @provincia.
  ///
  /// In es, this message translates to:
  /// **'Provincia'**
  String get provincia;

  /// No description provided for @canton.
  ///
  /// In es, this message translates to:
  /// **'Cantón'**
  String get canton;

  /// No description provided for @distrito.
  ///
  /// In es, this message translates to:
  /// **'Distrito'**
  String get distrito;

  /// No description provided for @nombre2.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombre2;

  /// No description provided for @relacion.
  ///
  /// In es, this message translates to:
  /// **'Relación'**
  String get relacion;

  /// No description provided for @agregarMiembro.
  ///
  /// In es, this message translates to:
  /// **'Agregar miembro'**
  String get agregarMiembro;

  /// No description provided for @padreLabel.
  ///
  /// In es, this message translates to:
  /// **'Padre de familia'**
  String get padreLabel;

  /// No description provided for @hijoLabel.
  ///
  /// In es, this message translates to:
  /// **'Hijo/a'**
  String get hijoLabel;

  /// No description provided for @cartago.
  ///
  /// In es, this message translates to:
  /// **'Cartago'**
  String get cartago;

  /// No description provided for @paraiso.
  ///
  /// In es, this message translates to:
  /// **'Paraíso'**
  String get paraiso;

  /// No description provided for @panelLider.
  ///
  /// In es, this message translates to:
  /// **'Panel del líder'**
  String get panelLider;

  /// No description provided for @tusMinisterios.
  ///
  /// In es, this message translates to:
  /// **'Tus ministerios'**
  String get tusMinisterios;

  /// No description provided for @sinMinisteriosAsignados.
  ///
  /// In es, this message translates to:
  /// **'No tienes ministerios asignados.'**
  String get sinMinisteriosAsignados;

  /// No description provided for @verPanelMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Gestionar ministerio'**
  String get verPanelMinisterio;

  /// No description provided for @miembrosActivos.
  ///
  /// In es, this message translates to:
  /// **'Miembros activos'**
  String get miembrosActivos;

  /// No description provided for @reunionesRegistradas.
  ///
  /// In es, this message translates to:
  /// **'Reuniones'**
  String get reunionesRegistradas;

  /// No description provided for @solicitudesPendientes.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes pendientes'**
  String get solicitudesPendientes;

  /// No description provided for @aprobar.
  ///
  /// In es, this message translates to:
  /// **'Aprobar'**
  String get aprobar;

  /// No description provided for @rechazar.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get rechazar;

  /// No description provided for @nuevoMiembroMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Agregar miembro'**
  String get nuevoMiembroMinisterio;

  /// No description provided for @tipoMiembro.
  ///
  /// In es, this message translates to:
  /// **'Tipo de miembro'**
  String get tipoMiembro;

  /// No description provided for @adulto.
  ///
  /// In es, this message translates to:
  /// **'Adulto'**
  String get adulto;

  /// No description provided for @menor.
  ///
  /// In es, this message translates to:
  /// **'Menor de edad'**
  String get menor;

  /// No description provided for @asistenciaMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Asistencia'**
  String get asistenciaMinisterio;

  /// No description provided for @nuevaReunion.
  ///
  /// In es, this message translates to:
  /// **'Nueva reunión'**
  String get nuevaReunion;

  /// No description provided for @tituloReunion.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la reunión'**
  String get tituloReunion;

  /// No description provided for @sinReuniones.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay reuniones registradas.'**
  String get sinReuniones;

  /// No description provided for @presentes.
  ///
  /// In es, this message translates to:
  /// **'Presentes'**
  String get presentes;

  /// No description provided for @ausentes.
  ///
  /// In es, this message translates to:
  /// **'Ausentes'**
  String get ausentes;

  /// No description provided for @justificacion.
  ///
  /// In es, this message translates to:
  /// **'Motivo de ausencia (opcional)'**
  String get justificacion;

  /// No description provided for @guardarAsistencia.
  ///
  /// In es, this message translates to:
  /// **'Guardar asistencia'**
  String get guardarAsistencia;

  /// No description provided for @asistenciaGuardada.
  ///
  /// In es, this message translates to:
  /// **'La asistencia se guardó correctamente.'**
  String get asistenciaGuardada;

  /// No description provided for @eventosMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Eventos del ministerio'**
  String get eventosMinisterio;

  /// No description provided for @nuevoEventoMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Crear evento'**
  String get nuevoEventoMinisterio;

  /// No description provided for @sinEventosMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay eventos para este ministerio.'**
  String get sinEventosMinisterio;

  /// No description provided for @fechaEvento.
  ///
  /// In es, this message translates to:
  /// **'Fecha del evento'**
  String get fechaEvento;

  /// No description provided for @horaInicio.
  ///
  /// In es, this message translates to:
  /// **'Hora de inicio'**
  String get horaInicio;

  /// No description provided for @horaFin.
  ///
  /// In es, this message translates to:
  /// **'Hora de cierre'**
  String get horaFin;

  /// No description provided for @cancelarEvento.
  ///
  /// In es, this message translates to:
  /// **'Cancelar evento'**
  String get cancelarEvento;

  /// No description provided for @eventoCancelado.
  ///
  /// In es, this message translates to:
  /// **'El evento se canceló.'**
  String get eventoCancelado;

  /// No description provided for @eventoCreado.
  ///
  /// In es, this message translates to:
  /// **'El evento se creó.'**
  String get eventoCreado;

  /// No description provided for @detalleEvento.
  ///
  /// In es, this message translates to:
  /// **'Detalle del evento'**
  String get detalleEvento;

  /// No description provided for @agregarAlCalendario.
  ///
  /// In es, this message translates to:
  /// **'Agregar al calendario'**
  String get agregarAlCalendario;

  /// No description provided for @errorAbrirCalendario.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el calendario. Revisa la app de calendario y sus permisos.'**
  String get errorAbrirCalendario;

  /// No description provided for @elegirProvincia.
  ///
  /// In es, this message translates to:
  /// **'Selecciona la provincia'**
  String get elegirProvincia;

  /// No description provided for @elegirCanton.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el cantón'**
  String get elegirCanton;

  /// No description provided for @elegirDistrito.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el distrito'**
  String get elegirDistrito;

  /// No description provided for @memAnterior.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get memAnterior;

  /// No description provided for @memSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get memSiguiente;

  /// No description provided for @memEnviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar solicitud'**
  String get memEnviar;

  /// No description provided for @memSi.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get memSi;

  /// No description provided for @memNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get memNo;

  /// No description provided for @memGaleria.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get memGaleria;

  /// No description provided for @memFoto.
  ///
  /// In es, this message translates to:
  /// **'Que sea de cerca, no de cuerpo completo.'**
  String get memFoto;

  /// No description provided for @memContacto.
  ///
  /// In es, this message translates to:
  /// **'Lo usaremos para contactarte.'**
  String get memContacto;

  /// No description provided for @memDonde.
  ///
  /// In es, this message translates to:
  /// **'Elige tu provincia, luego el cantón y el distrito.'**
  String get memDonde;

  /// No description provided for @memFecha.
  ///
  /// In es, this message translates to:
  /// **'Escribe el mes y el año (MM/AA).'**
  String get memFecha;

  /// No description provided for @memVarios.
  ///
  /// In es, this message translates to:
  /// **'Puedes elegir uno o varios.'**
  String get memVarios;

  /// No description provided for @memRequerido.
  ///
  /// In es, this message translates to:
  /// **'Completa este paso para continuar.'**
  String get memRequerido;

  /// No description provided for @memTelError.
  ///
  /// In es, this message translates to:
  /// **'Escribe los 8 dígitos de tu número.'**
  String get memTelError;

  /// No description provided for @memGracias.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias por tu solicitud!'**
  String get memGracias;

  /// No description provided for @memConfirmado.
  ///
  /// In es, this message translates to:
  /// **'Recibimos tu solicitud de membresía y confirmamos tu asistencia al evento.'**
  String get memConfirmado;

  /// No description provided for @memBienvenida.
  ///
  /// In es, this message translates to:
  /// **'Queremos conocerte un poco más'**
  String get memBienvenida;

  /// No description provided for @memIntroduccion.
  ///
  /// In es, this message translates to:
  /// **'Nos gustaría acompañarte en el camino de ser miembro de Cristo Viene. Con estas preguntas podemos conocerte un poco mejor y ponerte en contacto con las personas y ministerios que más te ayuden.'**
  String get memIntroduccion;

  /// No description provided for @memDuracion.
  ///
  /// In es, this message translates to:
  /// **'Toma unos 3 minutos.'**
  String get memDuracion;

  /// No description provided for @memCorrecciones.
  ///
  /// In es, this message translates to:
  /// **'Puedes regresar y corregir tus respuestas en cualquier momento.'**
  String get memCorrecciones;

  /// No description provided for @memComenzar.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get memComenzar;

  /// No description provided for @memCivil.
  ///
  /// In es, this message translates to:
  /// **'Estado civil'**
  String get memCivil;

  /// No description provided for @memDesde.
  ///
  /// In es, this message translates to:
  /// **'Asiste desde'**
  String get memDesde;

  /// No description provided for @memBautizo.
  ///
  /// In es, this message translates to:
  /// **'Bautizado en agua'**
  String get memBautizo;

  /// No description provided for @memRecibe.
  ///
  /// In es, this message translates to:
  /// **'Recibe discipulado'**
  String get memRecibe;

  /// No description provided for @memGrupo.
  ///
  /// In es, this message translates to:
  /// **'Grupos de discipulado'**
  String get memGrupo;

  /// No description provided for @memDa.
  ///
  /// In es, this message translates to:
  /// **'Da discipulado'**
  String get memDa;

  /// No description provided for @memSirve.
  ///
  /// In es, this message translates to:
  /// **'Sirve en ministerio'**
  String get memSirve;

  /// No description provided for @memEquipo.
  ///
  /// In es, this message translates to:
  /// **'Ministerios o equipos'**
  String get memEquipo;

  /// No description provided for @memImagen.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get memImagen;

  /// No description provided for @memSeleccion.
  ///
  /// In es, this message translates to:
  /// **'Seleccionados'**
  String get memSeleccion;

  /// No description provided for @memPregunta0.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos, ¿cuál es tu estado civil?'**
  String get memPregunta0;

  /// No description provided for @memPregunta1.
  ///
  /// In es, this message translates to:
  /// **'¿Cuál es tu número de teléfono móvil?'**
  String get memPregunta1;

  /// No description provided for @memPregunta2.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde vives?'**
  String get memPregunta2;

  /// No description provided for @memPregunta3.
  ///
  /// In es, this message translates to:
  /// **'¿Desde cuándo asistes a Cristo Viene?'**
  String get memPregunta3;

  /// No description provided for @memPregunta4.
  ///
  /// In es, this message translates to:
  /// **'¿Has sido bautizado(a) en agua en una iglesia cristiana evangélica?'**
  String get memPregunta4;

  /// No description provided for @memPregunta5.
  ///
  /// In es, this message translates to:
  /// **'¿Recibes discipulado?'**
  String get memPregunta5;

  /// No description provided for @memPregunta6.
  ///
  /// In es, this message translates to:
  /// **'¿En qué grupo(s) de discipulado estás?'**
  String get memPregunta6;

  /// No description provided for @memPregunta7.
  ///
  /// In es, this message translates to:
  /// **'¿Das discipulado?'**
  String get memPregunta7;

  /// No description provided for @memPregunta8.
  ///
  /// In es, this message translates to:
  /// **'¿Sirves en algún ministerio o equipo de trabajo?'**
  String get memPregunta8;

  /// No description provided for @memPregunta9.
  ///
  /// In es, this message translates to:
  /// **'¿En qué ministerio(s) o equipo(s) sirves?'**
  String get memPregunta9;

  /// No description provided for @memPregunta10.
  ///
  /// In es, this message translates to:
  /// **'Sube una foto donde se distinga bien tu rostro'**
  String get memPregunta10;

  /// No description provided for @memPregunta11.
  ///
  /// In es, this message translates to:
  /// **'Revisa tus respuestas antes de enviar'**
  String get memPregunta11;

  /// No description provided for @membresia.
  ///
  /// In es, this message translates to:
  /// **'Membresía'**
  String get membresia;

  /// No description provided for @inscribirmeEvento.
  ///
  /// In es, this message translates to:
  /// **'Confirmar asistencia'**
  String get inscribirmeEvento;

  /// No description provided for @cancelarInscripcionEvento.
  ///
  /// In es, this message translates to:
  /// **'Cancelar asistencia'**
  String get cancelarInscripcionEvento;

  /// No description provided for @asistenciaConfirmadaEvento.
  ///
  /// In es, this message translates to:
  /// **'Tu asistencia está confirmada.'**
  String get asistenciaConfirmadaEvento;

  /// No description provided for @asistenciaCanceladaEvento.
  ///
  /// In es, this message translates to:
  /// **'Se canceló tu asistencia.'**
  String get asistenciaCanceladaEvento;

  /// No description provided for @inscritosEvento.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} personas confirmadas'**
  String inscritosEvento(int cantidad);

  /// No description provided for @eventoNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Este evento ya no está disponible.'**
  String get eventoNoDisponible;

  /// No description provided for @horaFinDespuesInicio.
  ///
  /// In es, this message translates to:
  /// **'La hora de cierre debe ser posterior al inicio.'**
  String get horaFinDespuesInicio;

  /// No description provided for @miembroAgregado.
  ///
  /// In es, this message translates to:
  /// **'El miembro se agregó.'**
  String get miembroAgregado;

  /// No description provided for @miembros.
  ///
  /// In es, this message translates to:
  /// **'Miembros'**
  String get miembros;

  /// No description provided for @titulo.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get titulo;

  /// No description provided for @descripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descripcion;

  /// No description provided for @lugar.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get lugar;

  /// No description provided for @ministerioActivo.
  ///
  /// In es, this message translates to:
  /// **'Ministerio activo'**
  String get ministerioActivo;

  /// No description provided for @ministerioInactivo.
  ///
  /// In es, this message translates to:
  /// **'Ministerio inactivo'**
  String get ministerioInactivo;

  /// No description provided for @solicitudAprobada.
  ///
  /// In es, this message translates to:
  /// **'La solicitud fue aprobada.'**
  String get solicitudAprobada;

  /// No description provided for @miembroRemovido.
  ///
  /// In es, this message translates to:
  /// **'El miembro fue removido.'**
  String get miembroRemovido;

  /// No description provided for @errorCargarGestion.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los datos. Revisa tu conexión y permisos.'**
  String get errorCargarGestion;

  /// No description provided for @errorGuardarGestion.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el cambio. Inténtalo de nuevo.'**
  String get errorGuardarGestion;

  /// No description provided for @confirmarAccion.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres continuar con esta acción?'**
  String get confirmarAccion;

  /// No description provided for @perfilSinMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta de líder todavía no tiene un ministerio asignado.'**
  String get perfilSinMinisterio;

  /// No description provided for @panelEditor.
  ///
  /// In es, this message translates to:
  /// **'Panel del editor'**
  String get panelEditor;

  /// No description provided for @misPublicaciones.
  ///
  /// In es, this message translates to:
  /// **'Mis publicaciones'**
  String get misPublicaciones;

  /// No description provided for @crearPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Crear publicación'**
  String get crearPublicacion;

  /// No description provided for @todosEstados.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get todosEstados;

  /// No description provided for @estadoBorrador.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get estadoBorrador;

  /// No description provided for @estadoEnRevision.
  ///
  /// In es, this message translates to:
  /// **'En revisión'**
  String get estadoEnRevision;

  /// No description provided for @estadoPublicada.
  ///
  /// In es, this message translates to:
  /// **'Publicada'**
  String get estadoPublicada;

  /// No description provided for @editarBorrador.
  ///
  /// In es, this message translates to:
  /// **'Editar borrador'**
  String get editarBorrador;

  /// No description provided for @solicitarCambio.
  ///
  /// In es, this message translates to:
  /// **'Solicitar cambio'**
  String get solicitarCambio;

  /// No description provided for @cancelarRevision.
  ///
  /// In es, this message translates to:
  /// **'Cancelar revisión'**
  String get cancelarRevision;

  /// No description provided for @enviarRevision.
  ///
  /// In es, this message translates to:
  /// **'Enviar a revisión'**
  String get enviarRevision;

  /// No description provided for @guardarBorrador.
  ///
  /// In es, this message translates to:
  /// **'Guardar borrador'**
  String get guardarBorrador;

  /// No description provided for @sinPublicacionesEditor.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes publicaciones.'**
  String get sinPublicacionesEditor;

  /// No description provided for @motivoRechazo.
  ///
  /// In es, this message translates to:
  /// **'Motivo del rechazo'**
  String get motivoRechazo;

  /// No description provided for @imagenPortadaUrl.
  ///
  /// In es, this message translates to:
  /// **'URL de imagen de portada (opcional)'**
  String get imagenPortadaUrl;

  /// No description provided for @categoriaBoletin.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoriaBoletin;

  /// No description provided for @sinCategoria.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get sinCategoria;

  /// No description provided for @categoriaGeneral.
  ///
  /// In es, this message translates to:
  /// **'General'**
  String get categoriaGeneral;

  /// No description provided for @cambioEnRevision.
  ///
  /// In es, this message translates to:
  /// **'La solicitud de cambio se envió a revisión.'**
  String get cambioEnRevision;

  /// No description provided for @publicacionGuardada.
  ///
  /// In es, this message translates to:
  /// **'El borrador se guardó.'**
  String get publicacionGuardada;

  /// No description provided for @publicacionEnviada.
  ///
  /// In es, this message translates to:
  /// **'La publicación se envió a revisión.'**
  String get publicacionEnviada;

  /// No description provided for @revisionCancelada.
  ///
  /// In es, this message translates to:
  /// **'La revisión se canceló y volvió a borrador.'**
  String get revisionCancelada;

  /// No description provided for @errorEditor.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación. Revisa tu conexión y permisos.'**
  String get errorEditor;

  /// No description provided for @lecturaEditor.
  ///
  /// In es, this message translates to:
  /// **'Las publicaciones en revisión no se pueden editar. Puedes cancelar la revisión para volver a borrador.'**
  String get lecturaEditor;

  /// No description provided for @detallesPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Contenido de la publicación'**
  String get detallesPublicacion;

  /// No description provided for @elegirPortada.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar portada'**
  String get elegirPortada;

  /// No description provided for @imagenDemasiadoGrande.
  ///
  /// In es, this message translates to:
  /// **'La imagen no se pudo reducir al límite de 500 KB.'**
  String get imagenDemasiadoGrande;

  /// No description provided for @errorProcesarImagen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo procesar la imagen seleccionada.'**
  String get errorProcesarImagen;

  /// No description provided for @adminResumen.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get adminResumen;

  /// No description provided for @adminUsuarios.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get adminUsuarios;

  /// No description provided for @memRespuestas.
  ///
  /// In es, this message translates to:
  /// **'Ver respuestas'**
  String get memRespuestas;

  /// No description provided for @memRegistro.
  ///
  /// In es, this message translates to:
  /// **'Fecha de registro'**
  String get memRegistro;

  /// No description provided for @memActualizacion.
  ///
  /// In es, this message translates to:
  /// **'Última actualización'**
  String get memActualizacion;

  /// No description provided for @memEvento.
  ///
  /// In es, this message translates to:
  /// **'Evento de inscripción'**
  String get memEvento;

  /// No description provided for @memHistorial.
  ///
  /// In es, this message translates to:
  /// **'Historial de formularios'**
  String get memHistorial;

  /// No description provided for @memBuscar.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, correo o teléfono'**
  String get memBuscar;

  /// No description provided for @memVacio.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get memVacio;

  /// No description provided for @memFiltrar.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por fecha'**
  String get memFiltrar;

  /// No description provided for @memLimpiar.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get memLimpiar;

  /// No description provided for @memRecuperado.
  ///
  /// In es, this message translates to:
  /// **'Ficha recuperada · Fecha de última actualización disponible'**
  String get memRecuperado;

  /// No description provided for @memActualizar.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get memActualizar;

  /// No description provided for @memFormulario.
  ///
  /// In es, this message translates to:
  /// **'Formulario enviado'**
  String get memFormulario;

  /// No description provided for @adminMinisterios.
  ///
  /// In es, this message translates to:
  /// **'Ministerios'**
  String get adminMinisterios;

  /// No description provided for @adminBoletin.
  ///
  /// In es, this message translates to:
  /// **'Boletín'**
  String get adminBoletin;

  /// No description provided for @adminEventos.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get adminEventos;

  /// No description provided for @adminFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Ofrendas y cuentas'**
  String get adminFinanzas;

  /// No description provided for @adminCategorias.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get adminCategorias;

  /// No description provided for @adminAuditoria.
  ///
  /// In es, this message translates to:
  /// **'Auditoría'**
  String get adminAuditoria;

  /// No description provided for @adminLegal.
  ///
  /// In es, this message translates to:
  /// **'Legal'**
  String get adminLegal;

  /// No description provided for @rolUsuario.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get rolUsuario;

  /// No description provided for @rolLider.
  ///
  /// In es, this message translates to:
  /// **'Líder'**
  String get rolLider;

  /// No description provided for @rolEditor.
  ///
  /// In es, this message translates to:
  /// **'Editor'**
  String get rolEditor;

  /// No description provided for @rolAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get rolAdmin;

  /// No description provided for @activo.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get activo;

  /// No description provided for @desactivado.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get desactivado;

  /// No description provided for @crearMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Crear ministerio'**
  String get crearMinisterio;

  /// No description provided for @editarMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Editar ministerio'**
  String get editarMinisterio;

  /// No description provided for @asignarLider.
  ///
  /// In es, this message translates to:
  /// **'Asignar líder'**
  String get asignarLider;

  /// No description provided for @sinLider.
  ///
  /// In es, this message translates to:
  /// **'Sin líder asignado'**
  String get sinLider;

  /// No description provided for @desactivar.
  ///
  /// In es, this message translates to:
  /// **'Desactivar'**
  String get desactivar;

  /// No description provided for @desactivarMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Desactivar ministerio'**
  String get desactivarMinisterio;

  /// No description provided for @crearEvento.
  ///
  /// In es, this message translates to:
  /// **'Crear evento'**
  String get crearEvento;

  /// No description provided for @editarEvento.
  ///
  /// In es, this message translates to:
  /// **'Editar evento'**
  String get editarEvento;

  /// No description provided for @iniciativas.
  ///
  /// In es, this message translates to:
  /// **'Iniciativas'**
  String get iniciativas;

  /// No description provided for @bancos.
  ///
  /// In es, this message translates to:
  /// **'Bancos SINPE'**
  String get bancos;

  /// No description provided for @ofrendas.
  ///
  /// In es, this message translates to:
  /// **'Ofrendas recibidas'**
  String get ofrendas;

  /// No description provided for @crearIniciativa.
  ///
  /// In es, this message translates to:
  /// **'Crear iniciativa'**
  String get crearIniciativa;

  /// No description provided for @editarIniciativa.
  ///
  /// In es, this message translates to:
  /// **'Editar iniciativa'**
  String get editarIniciativa;

  /// No description provided for @crearBanco.
  ///
  /// In es, this message translates to:
  /// **'Agregar banco'**
  String get crearBanco;

  /// No description provided for @editarBanco.
  ///
  /// In es, this message translates to:
  /// **'Editar banco'**
  String get editarBanco;

  /// No description provided for @crearCategoria.
  ///
  /// In es, this message translates to:
  /// **'Agregar categoría'**
  String get crearCategoria;

  /// No description provided for @editarCategoria.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get editarCategoria;

  /// No description provided for @numeroCuenta.
  ///
  /// In es, this message translates to:
  /// **'Número de cuenta'**
  String get numeroCuenta;

  /// No description provided for @nombreCorto.
  ///
  /// In es, this message translates to:
  /// **'Nombre corto'**
  String get nombreCorto;

  /// No description provided for @numeroSinpe.
  ///
  /// In es, this message translates to:
  /// **'Número SINPE'**
  String get numeroSinpe;

  /// No description provided for @iban.
  ///
  /// In es, this message translates to:
  /// **'IBAN'**
  String get iban;

  /// No description provided for @moneda.
  ///
  /// In es, this message translates to:
  /// **'Moneda (CRC/USD)'**
  String get moneda;

  /// No description provided for @tipoCategoria.
  ///
  /// In es, this message translates to:
  /// **'Tipo de categoría'**
  String get tipoCategoria;

  /// No description provided for @boletinEnRevision.
  ///
  /// In es, this message translates to:
  /// **'Publicaciones por revisar'**
  String get boletinEnRevision;

  /// No description provided for @publicacionesPublicadas.
  ///
  /// In es, this message translates to:
  /// **'Publicaciones publicadas'**
  String get publicacionesPublicadas;

  /// No description provided for @aprobarPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Aprobar y publicar'**
  String get aprobarPublicacion;

  /// No description provided for @rechazarPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get rechazarPublicacion;

  /// No description provided for @archivarPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Archivar publicación'**
  String get archivarPublicacion;

  /// No description provided for @totalUsuarios.
  ///
  /// In es, this message translates to:
  /// **'Usuarios cargados (máx. 100)'**
  String get totalUsuarios;

  /// No description provided for @eventosActivos.
  ///
  /// In es, this message translates to:
  /// **'Eventos activos'**
  String get eventosActivos;

  /// No description provided for @sinDatosAdmin.
  ///
  /// In es, this message translates to:
  /// **'No hay registros para mostrar.'**
  String get sinDatosAdmin;

  /// No description provided for @confirmarDesactivar.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres desactivar este registro?'**
  String get confirmarDesactivar;

  /// No description provided for @sinLogsAdmin.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay registros de auditoría.'**
  String get sinLogsAdmin;

  /// No description provided for @legalHostingPendiente.
  ///
  /// In es, this message translates to:
  /// **'Los textos legales se sirven desde Firebase Hosting. El editor y despliegue de esas versiones se conectarán cuando quede configurado Hosting.'**
  String get legalHostingPendiente;

  /// No description provided for @crearUsuarioEnAuth.
  ///
  /// In es, this message translates to:
  /// **'Las cuentas de usuario se crean con el flujo verificado de registro. Para crear cuentas manualmente, usa Firebase Authentication.'**
  String get crearUsuarioEnAuth;

  /// No description provided for @ministerioEdadMinima.
  ///
  /// In es, this message translates to:
  /// **'Edad mínima'**
  String get ministerioEdadMinima;

  /// No description provided for @ministerioEdadMaxima.
  ///
  /// In es, this message translates to:
  /// **'Edad máxima'**
  String get ministerioEdadMaxima;

  /// No description provided for @ministerioEdadInvalida.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un rango válido de 0 a 120 años.'**
  String get ministerioEdadInvalida;

  /// No description provided for @elegirLogoMinisterio.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar logo'**
  String get elegirLogoMinisterio;

  /// No description provided for @formatosImagenSubida.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un archivo JPG, PNG o WebP de hasta 12 MB.'**
  String get formatosImagenSubida;

  /// No description provided for @cargarMasPredicas.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get cargarMasPredicas;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
