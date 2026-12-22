// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get panelFinanzas => 'Finances';

  @override
  String get panelRevision => 'Publications in review';

  @override
  String get panelCuenta => 'Account';

  @override
  String get panelRol => 'Role';

  @override
  String get panelActiva => 'Active';

  @override
  String get panelTu => 'You';

  @override
  String get panelSalir => 'Exit';

  @override
  String get registroAutorizacion => 'Parent or guardian permission';

  @override
  String get registroAutorizaciones => 'Registration permissions';

  @override
  String get registroEdadMinima =>
      'You must be at least 13 years old to register.';

  @override
  String get registroExplicaEdad =>
      'We use your date of birth to check the minimum age and determine whether your parent or legal guardian needs to approve your registration.';

  @override
  String get registroExplicaAutorizacion =>
      'Enter your parent or legal guardian’s email. We’ll send them a request so they can review and decide whether to approve your registration.';

  @override
  String get registroCorreoResponsable => 'Parent or guardian’s email';

  @override
  String get registroCorreoDistinto =>
      'Enter a valid email address that is different from yours.';

  @override
  String get registroEnviar => 'Send request';

  @override
  String get registroReenviar => 'Send a new link';

  @override
  String get registroConsultar => 'Check status';

  @override
  String get registroEsperaCorreo =>
      'Your account is pending. Ask your parent or guardian to check their inbox and share the account email shown below. They’ll need it to respond.';

  @override
  String get registroEsperaRevision =>
      'The church received the permission. Your account will become active once the church verifies your representative and approves the registration.';

  @override
  String get registroRechazado =>
      'Your request was declined and your account is still pending. You can send another request to your parent or guardian.';

  @override
  String get registroRevisionFecha =>
      'To correct this date, email admin@cristovienecr.com.';

  @override
  String get registroVerificarResponsable => 'Verify parent or guardian';

  @override
  String get registroVerificarInstruccion =>
      'Approve only after confirming that this person is the parent or legal guardian. Record how you verified them.';

  @override
  String get registroAprobarPresencial =>
      'Approve after in-person verification';

  @override
  String get registroAprobarContacto =>
      'Approve after verification through a known contact';

  @override
  String get registroSinAutorizaciones =>
      'There are no permissions awaiting review.';

  @override
  String get registroErrorRevision =>
      'Could not save your decision. Refresh the list and try again.';

  @override
  String panelAutor(String autor) {
    return 'Submitted by $autor';
  }

  @override
  String get meGustaContenido => 'Like';

  @override
  String get orarContenido => 'Pray';

  @override
  String get comentariosContenido => 'Comments';

  @override
  String get sinComentariosContenido => 'No comments yet.';

  @override
  String get escribeComentario => 'Write a comment';

  @override
  String get navInicio => 'Home';

  @override
  String get navEventos => 'Events';

  @override
  String get navPredicas => 'Sermons';

  @override
  String get navMinisterios => 'Ministries';

  @override
  String get navMas => 'More';

  @override
  String get proximamente => 'Coming soon';

  @override
  String get adminPanel => 'Admin panel';

  @override
  String get bienvenidaTitulo => 'Welcome to the Cristo Viene community';

  @override
  String get bienvenidaSubtitulo =>
      'Connecting people, sharing the gospel and serving our community.';

  @override
  String get empezar => 'Get started';

  @override
  String get iniciarSesion => 'Sign In';

  @override
  String get sinCuentaPregunta => 'Don\'t have an account yet?';

  @override
  String get crearCuentaLink => 'Create Account';

  @override
  String get correoElectronico => 'Email';

  @override
  String get mostrarContrasena => 'Show password';

  @override
  String get ocultarContrasena => 'Hide password';

  @override
  String get contrasena => 'Password';

  @override
  String get olvidasteContrasena => 'Forgot your password?';

  @override
  String get ingresar => 'Sign in';

  @override
  String get oContinuarCon => 'Or continue with';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get crearCuenta => 'Create Account';

  @override
  String get yaTienesCuenta => 'Already have an account?';

  @override
  String get iniciarSesionLink => 'Sign In';

  @override
  String get confirmarContrasena => 'Confirm password';

  @override
  String get registrar => 'Sign up';

  @override
  String get olvideContrasena => 'I forgot my password';

  @override
  String get olvideContrasenaDesc =>
      'Enter the email associated with your account';

  @override
  String get enviarCodigo => 'Send Code';

  @override
  String get codigoVerificacion => 'Verification code';

  @override
  String get codigoVerificacionDesc =>
      'Enter the code you received to verify your identity';

  @override
  String get validar => 'Verify';

  @override
  String get noRecibisteCodigo => 'Didn\'t receive the code?';

  @override
  String get reenviar => 'Resend';

  @override
  String get codigoReenviado => 'We sent you a new code.';

  @override
  String get cambiarContrasena => 'Change password';

  @override
  String get cambiarContrasenaDesc =>
      'Create a secure password you can remember';

  @override
  String get nuevaContrasena => 'New password';

  @override
  String get confirmarNuevaContrasena => 'Confirm new password';

  @override
  String get continuar => 'Continue';

  @override
  String get contrasenaActualizada =>
      'Your password was updated. Please sign in.';

  @override
  String get completarPerfilTitulo => 'Complete your profile';

  @override
  String get completarPerfilDesc =>
      'We need a few details to finish creating your account.';

  @override
  String get nombre => 'First name';

  @override
  String get primerApellido => 'Last name';

  @override
  String get segundoApellido => 'Second last name (optional)';

  @override
  String get genero => 'Gender';

  @override
  String get hombre => 'Male';

  @override
  String get mujer => 'Female';

  @override
  String get fechaNacimiento => 'Date of birth';

  @override
  String get accesoDenegadoTitulo => 'Restricted access';

  @override
  String get accesoDenegadoDesc =>
      'The web version is for administrators only. Please use the mobile app.';

  @override
  String get cerrarSesion => 'Sign out';

  @override
  String get legalTerminosTitulo => 'Terms and conditions';

  @override
  String get legalPoliticasTitulo => 'Privacy policy';

  @override
  String get legalTerminosEncabezado => 'Our terms';

  @override
  String get legalPoliticasEncabezado => 'Our policies';

  @override
  String legalUltimaActualizacion(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Last updated: $fechaString';
  }

  @override
  String get errLegal => 'We couldn\'t load the document.';

  @override
  String get reintentar => 'Retry';

  @override
  String get errCampoRequerido => 'This field is required';

  @override
  String get errCorreoInvalido => 'Enter a valid email';

  @override
  String get errContrasenaDebil =>
      'At least 8 characters, with letters and numbers';

  @override
  String get errContrasenasNoCoinciden => 'Passwords don\'t match';

  @override
  String get errCodigoIncompleto => 'Enter all 6 digits';

  @override
  String get errGenero => 'Select your gender';

  @override
  String get errFechaNacimiento => 'Select your date of birth';

  @override
  String get errCredenciales =>
      'Check your email and password. If you signed up with Google or Apple, use that provider’s button to sign in.';

  @override
  String get errCodigoInvalido => 'The code is incorrect';

  @override
  String get errCodigoExpirado => 'The code expired. Request a new one';

  @override
  String get errDemasiadosIntentos => 'Too many attempts. Try again later';

  @override
  String get errSinConexion => 'No connection. Check your internet';

  @override
  String get errNoDisponible => 'Not available right now';

  @override
  String get errRegistro => 'We couldn\'t complete the registration';

  @override
  String get errDesconocido => 'Something went wrong. Try again';

  @override
  String holaNombre(String nombre) {
    return 'Hi, $nombre!';
  }

  @override
  String get esUnGustoTenerteAqui => 'We\'re glad to have you here';

  @override
  String get unaIglesiaUnaFamilia => 'One church, one family';

  @override
  String get heroDescripcion =>
      'Connecting people, sharing the gospel and serving our community.';

  @override
  String get accesoBiblia => 'Bible';

  @override
  String get accesoBoletin => 'Bulletin';

  @override
  String get accesoOfrendar => 'Give';

  @override
  String get accesoOraciones => 'Prayers';

  @override
  String get proximoEvento => 'Next event';

  @override
  String get noticias => 'News';

  @override
  String get buscar => 'Search';

  @override
  String get proximos => 'Upcoming';

  @override
  String get pasados => 'Past';

  @override
  String get predicaAbrirSoundCloud => 'Open in SoundCloud';

  @override
  String get predicaFuenteSoundCloud => 'Source: SoundCloud';

  @override
  String get predicaErrorSoundCloud => 'Could not open SoundCloud.';

  @override
  String get serie => 'Series';

  @override
  String minutos(int n) {
    return '$n min';
  }

  @override
  String get categoriaDiscipulado => 'Discipleship';

  @override
  String get categoriaNuevasGeneraciones => 'New generations';

  @override
  String get sobreEsteMinisterio => 'About this ministry';

  @override
  String get ministerioEdades => 'Ages';

  @override
  String get ministerioReuniones => 'Meetings';

  @override
  String get ministerioLugar => 'Place';

  @override
  String get unirme => 'Join';

  @override
  String get proximosEventos => 'Upcoming events';

  @override
  String get loMasReciente => 'Most recent';

  @override
  String get peticionesTitulo => 'Prayer requests';

  @override
  String get peticionesDescripcion =>
      'Join in prayer for our community\'s needs. God hears every request.';

  @override
  String get agregarPeticion => 'Add request';

  @override
  String get misPeticionesTitulo => 'My prayer requests';

  @override
  String get misPeticionesDescripcion =>
      'After 14 days, we archive your request and delete its comments and replies. We delete the request one year later.';

  @override
  String get activas => 'Active';

  @override
  String get inactivas => 'Archived';

  @override
  String get solicitudOracion => 'Prayer request';

  @override
  String get solicitudOracionDescripcion =>
      'Do you have a special request? We would love to pray for you.';

  @override
  String get publicarAnonima => 'Post anonymously';

  @override
  String get tuPeticion => 'Your prayer request';

  @override
  String get anonimo => 'Anonymous';

  @override
  String get enviar => 'Send';

  @override
  String get peticionEnviada => 'Your request was sent.';

  @override
  String get notificacionesSinLeer => 'Unread notifications';

  @override
  String get notificacionesTitulo => 'Notifications';

  @override
  String get filtroTodas => 'All';

  @override
  String get filtroEventos => 'Events';

  @override
  String get filtroAnuncios => 'Announcements';

  @override
  String get filtroMinisterios => 'Ministries';

  @override
  String get ofrendasTitulo => 'Giving';

  @override
  String get ofrendasApoyar => 'What would you like to support?';

  @override
  String get ofrendasApoyarDescripcion => 'Select a church initiative.';

  @override
  String get ofrendaBuenSamaritano => 'Good Samaritan';

  @override
  String get ofrendaBuenSamaritanoDesc =>
      'Supporting the families who need it most.';

  @override
  String get ofrendaCasaNueva => 'New House';

  @override
  String get ofrendaCasaNuevaDesc => 'Help build our new temple.';

  @override
  String get ofrendaMisiones => 'Missions';

  @override
  String get ofrendaMisionesDesc =>
      'Help the message of redemption reach beyond borders.';

  @override
  String get ofrendaOtro => 'Other';

  @override
  String get ofrendaOtroDesc =>
      'Help maintain the temple and/or any other cause.';

  @override
  String get banco => 'Bank';

  @override
  String get monto => 'Amount';

  @override
  String get otro => 'Other';

  @override
  String get donarAhora => 'Donate now';

  @override
  String get otrasFormasDeOfrendar => 'Other ways to give';

  @override
  String get transferencia => 'Transfer';

  @override
  String get cuentaNumero => 'Account';

  @override
  String get cuentaCliente => 'Customer account';

  @override
  String get cuentaIban => 'IBAN account';

  @override
  String get concepto => 'Concept';

  @override
  String get beneficiario => 'Name';

  @override
  String get colones => 'Colones';

  @override
  String get dolares => 'Dollars';

  @override
  String get cerrar => 'Close';

  @override
  String get libros => 'Books';

  @override
  String get sinContenido => 'There is no content yet.';

  @override
  String get miPerfil => 'My profile';

  @override
  String get misPeticionesOracion => 'My prayer requests';

  @override
  String get configuracion => 'Settings';

  @override
  String get ayuda => 'Help';

  @override
  String get informacionApp => 'App information';

  @override
  String get otrasOpciones => 'Other options';

  @override
  String get editarFoto => 'Edit photo';

  @override
  String get seleccionarGaleria => 'Select from gallery';

  @override
  String get tomarFoto => 'Take photo';

  @override
  String get cancelar => 'Cancel';

  @override
  String get guardar => 'Save';

  @override
  String get guardarCambios => 'Save changes';

  @override
  String get cambiarNombreVisible => 'Change name';

  @override
  String get cambiarCorreo => 'Change email';

  @override
  String get cambiarTelefono => 'Change phone number';

  @override
  String get cambiarFechaNacimiento => 'Change date of birth';

  @override
  String get seleccionarGenero => 'Select gender';

  @override
  String get nombreVisible => 'Display name';

  @override
  String get correoElectronicoLabel => 'Email';

  @override
  String get telefonoLabel => 'Phone';

  @override
  String get fechaNacimientoLabel => 'Date of birth';

  @override
  String get generoLabel => 'Gender';

  @override
  String get nombreSePuedeCambiar => 'The name can only be changed 2 times';

  @override
  String get cerrarSesionTitulo => 'Are you sure you want to sign out?';

  @override
  String get cerrarSesionDesc =>
      'Your session will be closed on this device. You can sign in again whenever you want.';

  @override
  String get aceptar => 'Accept';

  @override
  String get informacion => 'Information';

  @override
  String get politicasPrivacidad => 'Privacy policy';

  @override
  String get terminosCondiciones => 'Terms and conditions';

  @override
  String get cambioGuardado => 'Change saved successfully.';

  @override
  String get sinFotoUrl => 'No profile photo';

  @override
  String get editarPerfil => 'Edit profile';

  @override
  String get notificaciones => 'Notifications';

  @override
  String get seguridad => 'Security';

  @override
  String get idioma => 'Language';

  @override
  String get apariencia => 'Appearance';

  @override
  String get informacionFamiliar => 'Family Information';

  @override
  String get notifGenerales => 'General notifications';

  @override
  String get notifGeneralesDesc => 'Reminders, announcements and church news.';

  @override
  String get notifEventos => 'Events and activities';

  @override
  String get notifEventosDesc => 'Meetings, ministries and special events.';

  @override
  String get notifNoticias => 'News and content';

  @override
  String get notifNoticiasDesc => 'Articles, verse of the day and posts.';

  @override
  String get eligeNotificaciones =>
      'Choose which notifications you want to receive and how.';

  @override
  String get administraSeguridad => 'Manage your account security.';

  @override
  String get cambiarContrasenaLabel => 'Password';

  @override
  String get dosPasosLabel => 'Two-step authentication';

  @override
  String get dosPasosDesc => 'Add an extra layer of security';

  @override
  String get sesionesActivas => 'Active sessions';

  @override
  String get sesionesActivasDesc => 'Review the devices where you signed in.';

  @override
  String get seleccionaIdioma => 'Select the app language.';

  @override
  String get espanol => 'Spanish';

  @override
  String get ingles => 'English';

  @override
  String get personalizaApariencia => 'Customize the app appearance.';

  @override
  String get tema => 'Theme';

  @override
  String get claro => 'Light';

  @override
  String get oscuro => 'Dark';

  @override
  String get sistema => 'System';

  @override
  String get coloresAcento => 'Accent colors';

  @override
  String get coloresAcentoDesc => 'Choose the main color for active elements';

  @override
  String get tamanoTexto => 'Text size';

  @override
  String get tamanoTextoDesc => 'Adjust the text size in the app';

  @override
  String get pequeno => 'Small';

  @override
  String get normal => 'Normal';

  @override
  String get grande => 'Large';

  @override
  String get gestionaFamilia => 'Manage your family information';

  @override
  String get miembrosFamilia => 'Family members';

  @override
  String get miembrosFamiliaDesc => 'View, add and edit member information';

  @override
  String get direccion => 'Address';

  @override
  String get direccionDesc => 'Your home address';

  @override
  String get contactoEmergencia => 'Emergency contact';

  @override
  String get contactoEmergenciaDesc =>
      'Contact information in case of emergency';

  @override
  String get provincia => 'Province';

  @override
  String get canton => 'Canton';

  @override
  String get distrito => 'District';

  @override
  String get nombre2 => 'Name';

  @override
  String get relacion => 'Relationship';

  @override
  String get agregarMiembro => 'Add member';

  @override
  String get padreLabel => 'Head of household';

  @override
  String get hijoLabel => 'Son/Daughter';

  @override
  String get cartago => 'Cartago';

  @override
  String get paraiso => 'Paraíso';

  @override
  String get panelLider => 'Leader dashboard';

  @override
  String get tusMinisterios => 'Your ministries';

  @override
  String get sinMinisteriosAsignados => 'You have no ministries assigned.';

  @override
  String get verPanelMinisterio => 'Manage ministry';

  @override
  String get miembrosActivos => 'Active members';

  @override
  String get reunionesRegistradas => 'Meetings';

  @override
  String get solicitudesPendientes => 'Pending requests';

  @override
  String get aprobar => 'Approve';

  @override
  String get rechazar => 'Reject';

  @override
  String get nuevoMiembroMinisterio => 'Add member';

  @override
  String get tipoMiembro => 'Member type';

  @override
  String get adulto => 'Adult';

  @override
  String get menor => 'Minor';

  @override
  String get asistenciaMinisterio => 'Attendance';

  @override
  String get nuevaReunion => 'New meeting';

  @override
  String get tituloReunion => 'Meeting name';

  @override
  String get sinReuniones => 'No meetings have been recorded yet.';

  @override
  String get presentes => 'Present';

  @override
  String get ausentes => 'Absent';

  @override
  String get justificacion => 'Reason for absence (optional)';

  @override
  String get guardarAsistencia => 'Save attendance';

  @override
  String get asistenciaGuardada => 'Attendance saved successfully.';

  @override
  String get eventosMinisterio => 'Ministry events';

  @override
  String get nuevoEventoMinisterio => 'Create event';

  @override
  String get sinEventosMinisterio =>
      'There are no events for this ministry yet.';

  @override
  String get fechaEvento => 'Event date';

  @override
  String get horaInicio => 'Start time';

  @override
  String get horaFin => 'End time';

  @override
  String get cancelarEvento => 'Cancel event';

  @override
  String get eventoCancelado => 'The event was canceled.';

  @override
  String get eventoCreado => 'Event created.';

  @override
  String get detalleEvento => 'Event details';

  @override
  String get agregarAlCalendario => 'Add to calendar';

  @override
  String get errorAbrirCalendario =>
      'Could not open the calendar. Check your calendar app and its permissions.';

  @override
  String get elegirProvincia => 'Choose a province';

  @override
  String get elegirCanton => 'Choose a canton';

  @override
  String get elegirDistrito => 'Choose a district';

  @override
  String get memAnterior => 'Previous';

  @override
  String get memSiguiente => 'Next';

  @override
  String get memEnviar => 'Submit request';

  @override
  String get memSi => 'Yes';

  @override
  String get memNo => 'No';

  @override
  String get memGaleria => 'Gallery';

  @override
  String get memFoto => 'Use a close-up of your face.';

  @override
  String get memContacto => 'We will use it to contact you.';

  @override
  String get memDonde => 'Choose a province, then a canton and district.';

  @override
  String get memFecha => 'Enter the month and year (MM/YY).';

  @override
  String get memVarios => 'Choose one or more.';

  @override
  String get memRequerido => 'Complete this step to continue.';

  @override
  String get memTelError => 'Enter your 8-digit phone number.';

  @override
  String get memGracias => 'Thank you for applying!';

  @override
  String get memConfirmado =>
      'We received your membership application and confirmed your attendance.';

  @override
  String get memBienvenida => 'We want to get to know you better';

  @override
  String get memIntroduccion =>
      'We’d like to support you as you become a member of Cristo Viene. These questions help us get to know you and connect you with the people and ministries that can best support you.';

  @override
  String get memDuracion => 'It takes about 3 minutes.';

  @override
  String get memCorrecciones =>
      'You can go back and edit your answers at any time.';

  @override
  String get memComenzar => 'Get started';

  @override
  String get memCivil => 'Marital status';

  @override
  String get memDesde => 'Attending since';

  @override
  String get memBautizo => 'Baptized in water';

  @override
  String get memRecibe => 'Receives discipleship';

  @override
  String get memGrupo => 'Discipleship groups';

  @override
  String get memDa => 'Leads discipleship';

  @override
  String get memSirve => 'Serves in a ministry';

  @override
  String get memEquipo => 'Ministries or teams';

  @override
  String get memImagen => 'Photo';

  @override
  String get memSeleccion => 'Selected';

  @override
  String get memPregunta0 => 'What is your marital status?';

  @override
  String get memPregunta1 => 'What is your mobile phone number?';

  @override
  String get memPregunta2 => 'Where do you live?';

  @override
  String get memPregunta3 => 'When did you start attending Cristo Viene?';

  @override
  String get memPregunta4 =>
      'Have you been baptized in water in an evangelical Christian church?';

  @override
  String get memPregunta5 => 'Do you receive discipleship?';

  @override
  String get memPregunta6 => 'Which discipleship groups do you attend?';

  @override
  String get memPregunta7 => 'Do you lead discipleship?';

  @override
  String get memPregunta8 => 'Do you serve in a ministry or team?';

  @override
  String get memPregunta9 => 'Which ministries or teams do you serve in?';

  @override
  String get memPregunta10 => 'Upload a photo that clearly shows your face';

  @override
  String get memPregunta11 => 'Review your answers before submitting';

  @override
  String get membresia => 'Membership';

  @override
  String get inscribirmeEvento => 'Confirm attendance';

  @override
  String get cancelarInscripcionEvento => 'Cancel attendance';

  @override
  String get asistenciaConfirmadaEvento => 'Your attendance is confirmed.';

  @override
  String get asistenciaCanceladaEvento => 'Your attendance was canceled.';

  @override
  String inscritosEvento(int cantidad) {
    return '$cantidad people confirmed';
  }

  @override
  String get eventoNoDisponible => 'This event is no longer available.';

  @override
  String get horaFinDespuesInicio =>
      'The end time must be later than the start time.';

  @override
  String get miembroAgregado => 'Member added.';

  @override
  String get miembros => 'Members';

  @override
  String get titulo => 'Title';

  @override
  String get descripcion => 'Description';

  @override
  String get lugar => 'Location';

  @override
  String get ministerioActivo => 'Active ministry';

  @override
  String get ministerioInactivo => 'Inactive ministry';

  @override
  String get solicitudAprobada => 'The request was approved.';

  @override
  String get miembroRemovido => 'The member was removed.';

  @override
  String get errorCargarGestion =>
      'Could not load the data. Check your connection and permissions.';

  @override
  String get errorGuardarGestion => 'Could not save the change. Try again.';

  @override
  String get confirmarAccion => 'Do you want to continue with this action?';

  @override
  String get perfilSinMinisterio =>
      'Your leader account does not have an assigned ministry yet.';

  @override
  String get panelEditor => 'Editor dashboard';

  @override
  String get misPublicaciones => 'My posts';

  @override
  String get crearPublicacion => 'Create post';

  @override
  String get todosEstados => 'All';

  @override
  String get estadoBorrador => 'Draft';

  @override
  String get estadoEnRevision => 'In review';

  @override
  String get estadoPublicada => 'Published';

  @override
  String get editarBorrador => 'Edit draft';

  @override
  String get solicitarCambio => 'Request a change';

  @override
  String get cancelarRevision => 'Cancel review';

  @override
  String get enviarRevision => 'Send for review';

  @override
  String get guardarBorrador => 'Save draft';

  @override
  String get sinPublicacionesEditor => 'You do not have any posts yet.';

  @override
  String get motivoRechazo => 'Reason for rejection';

  @override
  String get imagenPortadaUrl => 'Cover image URL (optional)';

  @override
  String get categoriaBoletin => 'Category';

  @override
  String get sinCategoria => 'Uncategorized';

  @override
  String get categoriaGeneral => 'General';

  @override
  String get cambioEnRevision => 'The change request was sent for review.';

  @override
  String get publicacionGuardada => 'Draft saved.';

  @override
  String get publicacionEnviada => 'The post was sent for review.';

  @override
  String get revisionCancelada => 'Review canceled and returned to draft.';

  @override
  String get errorEditor =>
      'The operation could not be completed. Check your connection and permissions.';

  @override
  String get lecturaEditor =>
      'Posts in review cannot be edited. You can cancel review to return to draft.';

  @override
  String get detallesPublicacion => 'Post content';

  @override
  String get elegirPortada => 'Choose cover image';

  @override
  String get imagenDemasiadoGrande =>
      'The image could not be compressed below 500 KB.';

  @override
  String get errorProcesarImagen =>
      'The selected image could not be processed.';

  @override
  String get adminResumen => 'Overview';

  @override
  String get adminUsuarios => 'Users';

  @override
  String get memRespuestas => 'View responses';

  @override
  String get memRegistro => 'Registration date';

  @override
  String get memActualizacion => 'Last updated';

  @override
  String get memEvento => 'Registration event';

  @override
  String get memHistorial => 'Form history';

  @override
  String get memBuscar => 'Search by name, email or phone';

  @override
  String get memVacio => 'No results';

  @override
  String get memFiltrar => 'Filter by date';

  @override
  String get memLimpiar => 'Clear filters';

  @override
  String get memRecuperado => 'Recovered record · Last known update';

  @override
  String get memActualizar => 'Refresh';

  @override
  String get memFormulario => 'Submitted form';

  @override
  String get adminMinisterios => 'Ministries';

  @override
  String get adminBoletin => 'Bulletin';

  @override
  String get adminEventos => 'Events';

  @override
  String get adminFinanzas => 'Offerings and accounts';

  @override
  String get adminCategorias => 'Categories';

  @override
  String get adminAuditoria => 'Audit log';

  @override
  String get adminLegal => 'Legal';

  @override
  String get rolUsuario => 'User';

  @override
  String get rolLider => 'Leader';

  @override
  String get rolEditor => 'Editor';

  @override
  String get rolAdmin => 'Administrator';

  @override
  String get activo => 'Active';

  @override
  String get desactivado => 'Inactive';

  @override
  String get crearMinisterio => 'Create ministry';

  @override
  String get editarMinisterio => 'Edit ministry';

  @override
  String get asignarLider => 'Assign leader';

  @override
  String get sinLider => 'No leader assigned';

  @override
  String get desactivar => 'Deactivate';

  @override
  String get desactivarMinisterio => 'Deactivate ministry';

  @override
  String get crearEvento => 'Create event';

  @override
  String get editarEvento => 'Edit event';

  @override
  String get iniciativas => 'Initiatives';

  @override
  String get bancos => 'SINPE banks';

  @override
  String get ofrendas => 'Received offerings';

  @override
  String get crearIniciativa => 'Create initiative';

  @override
  String get editarIniciativa => 'Edit initiative';

  @override
  String get crearBanco => 'Add bank';

  @override
  String get editarBanco => 'Edit bank';

  @override
  String get crearCategoria => 'Add category';

  @override
  String get editarCategoria => 'Edit category';

  @override
  String get numeroCuenta => 'Account number';

  @override
  String get nombreCorto => 'Short name';

  @override
  String get numeroSinpe => 'SINPE number';

  @override
  String get iban => 'IBAN';

  @override
  String get moneda => 'Currency (CRC/USD)';

  @override
  String get tipoCategoria => 'Category type';

  @override
  String get boletinEnRevision => 'Posts awaiting review';

  @override
  String get publicacionesPublicadas => 'Published posts';

  @override
  String get aprobarPublicacion => 'Approve and publish';

  @override
  String get rechazarPublicacion => 'Reject';

  @override
  String get archivarPublicacion => 'Archive post';

  @override
  String get totalUsuarios => 'Users loaded (max. 100)';

  @override
  String get eventosActivos => 'Active events';

  @override
  String get sinDatosAdmin => 'There are no records to show.';

  @override
  String get confirmarDesactivar => 'Do you want to deactivate this record?';

  @override
  String get sinLogsAdmin => 'There are no audit records yet.';

  @override
  String get legalHostingPendiente =>
      'Legal text is served from Firebase Hosting. The editor and publishing flow will be connected when Hosting is configured.';

  @override
  String get crearUsuarioEnAuth =>
      'User accounts are created through the verified registration flow. Create manual accounts from Firebase Authentication.';

  @override
  String get ministerioEdadMinima => 'Minimum age';

  @override
  String get ministerioEdadMaxima => 'Maximum age';

  @override
  String get ministerioEdadInvalida => 'Enter a valid age range from 0 to 120.';

  @override
  String get elegirLogoMinisterio => 'Select logo';

  @override
  String get formatosImagenSubida =>
      'Choose a JPG, PNG or WebP file up to 12 MB.';

  @override
  String get cargarMasPredicas => 'Load more';
}
