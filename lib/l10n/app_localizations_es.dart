// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get panelFinanzas => 'Finanzas';

  @override
  String get panelRevision => 'Publicaciones en revisión';

  @override
  String get panelCuenta => 'Cuenta';

  @override
  String get panelRol => 'Rol';

  @override
  String get panelActiva => 'Activa';

  @override
  String get panelTu => 'Tú';

  @override
  String get panelSalir => 'Salir';

  @override
  String get registroAutorizacion => 'Autorización del responsable';

  @override
  String get registroAutorizaciones => 'Autorizaciones de registro';

  @override
  String get registroEdadMinima =>
      'Debes tener al menos 13 años para registrarte.';

  @override
  String get registroExplicaEdad =>
      'Usamos tu fecha de nacimiento para comprobar la edad mínima y saber si tu madre, padre o representante legal debe autorizar tu registro.';

  @override
  String get registroExplicaAutorizacion =>
      'Ingresa el correo de tu madre, padre o representante legal. Le enviaremos una solicitud para que decida si autoriza tu registro.';

  @override
  String get registroCorreoResponsable => 'Correo del responsable';

  @override
  String get registroCorreoDistinto =>
      'Escribe un correo válido, diferente al de tu cuenta.';

  @override
  String get registroEnviar => 'Enviar solicitud';

  @override
  String get registroReenviar => 'Enviar un enlace nuevo';

  @override
  String get registroConsultar => 'Consultar estado';

  @override
  String get registroEsperaCorreo =>
      'Tu cuenta está pendiente. Pide a tu responsable que revise su correo y comparte con esa persona el correo de tu cuenta que aparece abajo. Lo necesitará para responder.';

  @override
  String get registroEsperaRevision =>
      'La iglesia recibió la autorización. Tu cuenta se activará cuando confirme que la persona puede representarte y apruebe el registro.';

  @override
  String get registroRechazado =>
      'Tu solicitud fue rechazada y tu cuenta sigue pendiente. Puedes enviar otra solicitud a tu responsable.';

  @override
  String get registroRevisionFecha =>
      'Para corregir esta fecha, escribe a admin@cristovienecr.com.';

  @override
  String get registroVerificarResponsable => 'Verificar al responsable';

  @override
  String get registroVerificarInstruccion =>
      'Aprueba solo después de confirmar que esta persona es la madre, el padre o el representante legal. Registra cómo lo comprobaste.';

  @override
  String get registroAprobarPresencial => 'Aprobar tras verificar en persona';

  @override
  String get registroAprobarContacto =>
      'Aprobar tras verificar por contacto conocido';

  @override
  String get registroSinAutorizaciones =>
      'No hay autorizaciones pendientes de revisión.';

  @override
  String get registroErrorRevision =>
      'No se pudo guardar la decisión. Actualiza la lista y vuelve a intentarlo.';

  @override
  String panelAutor(String autor) {
    return 'Enviada por $autor';
  }

  @override
  String get meGustaContenido => 'Me gusta';

  @override
  String get orarContenido => 'Orar';

  @override
  String get comentariosContenido => 'Comentarios';

  @override
  String get sinComentariosContenido => 'Todavía no hay comentarios.';

  @override
  String get escribeComentario => 'Escribe un comentario';

  @override
  String get navInicio => 'Inicio';

  @override
  String get navEventos => 'Eventos';

  @override
  String get navPredicas => 'Prédicas';

  @override
  String get navMinisterios => 'Ministerios';

  @override
  String get navMas => 'Más';

  @override
  String get proximamente => 'Próximamente';

  @override
  String get adminPanel => 'Panel de administración';

  @override
  String get bienvenidaTitulo => 'Bienvenido a la comunidad de Cristo Viene';

  @override
  String get bienvenidaSubtitulo =>
      'Conectando personas, compartiendo el evangelio y sirviendo a nuestra comunidad.';

  @override
  String get empezar => 'Empezar';

  @override
  String get iniciarSesion => 'Iniciar Sesión';

  @override
  String get sinCuentaPregunta => '¿Aún no tienes cuenta?';

  @override
  String get crearCuentaLink => 'Crear Cuenta';

  @override
  String get correoElectronico => 'Correo electrónico';

  @override
  String get mostrarContrasena => 'Mostrar contraseña';

  @override
  String get ocultarContrasena => 'Ocultar contraseña';

  @override
  String get contrasena => 'Contraseña';

  @override
  String get olvidasteContrasena => '¿Olvidaste tu contraseña?';

  @override
  String get ingresar => 'Ingresar';

  @override
  String get oContinuarCon => 'O Continuar Con';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get crearCuenta => 'Crear Cuenta';

  @override
  String get yaTienesCuenta => '¿Ya tienes cuenta?';

  @override
  String get iniciarSesionLink => 'Iniciar Sesión';

  @override
  String get confirmarContrasena => 'Confirmar contraseña';

  @override
  String get registrar => 'Registrar';

  @override
  String get olvideContrasena => 'Olvidé mi contraseña';

  @override
  String get olvideContrasenaDesc =>
      'Ingresa el correo electrónico asociado a tu cuenta';

  @override
  String get enviarCodigo => 'Enviar Código';

  @override
  String get codigoVerificacion => 'Código de verificación';

  @override
  String get codigoVerificacionDesc =>
      'Ingresa el código que recibiste para verificar tu identidad';

  @override
  String get validar => 'Validar';

  @override
  String get noRecibisteCodigo => '¿No recibiste el código?';

  @override
  String get reenviar => 'Reenviar';

  @override
  String get codigoReenviado => 'Te enviamos un nuevo código.';

  @override
  String get cambiarContrasena => 'Cambiar contraseña';

  @override
  String get cambiarContrasenaDesc =>
      'Crea una contraseña segura que puedas recordar';

  @override
  String get nuevaContrasena => 'Nueva contraseña';

  @override
  String get confirmarNuevaContrasena => 'Confirmar nueva contraseña';

  @override
  String get continuar => 'Continuar';

  @override
  String get contrasenaActualizada =>
      'Tu contraseña fue actualizada. Inicia sesión.';

  @override
  String get completarPerfilTitulo => 'Completa tu perfil';

  @override
  String get completarPerfilDesc =>
      'Necesitamos unos datos para terminar de crear tu cuenta.';

  @override
  String get nombre => 'Nombre';

  @override
  String get primerApellido => 'Primer apellido';

  @override
  String get segundoApellido => 'Segundo apellido (opcional)';

  @override
  String get genero => 'Género';

  @override
  String get hombre => 'Hombre';

  @override
  String get mujer => 'Mujer';

  @override
  String get fechaNacimiento => 'Fecha de nacimiento';

  @override
  String get accesoDenegadoTitulo => 'Acceso restringido';

  @override
  String get accesoDenegadoDesc =>
      'La versión web es solo para administradores. Usa la aplicación móvil.';

  @override
  String get cerrarSesion => 'Cerrar sesión';

  @override
  String get legalTerminosTitulo => 'Términos y condiciones';

  @override
  String get legalPoliticasTitulo => 'Políticas de privacidad';

  @override
  String get legalTerminosEncabezado => 'Nuestros términos';

  @override
  String get legalPoliticasEncabezado => 'Nuestras políticas';

  @override
  String legalUltimaActualizacion(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Última actualización: $fechaString';
  }

  @override
  String get errLegal => 'No pudimos cargar el documento.';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get errCampoRequerido => 'Este campo es obligatorio';

  @override
  String get errCorreoInvalido => 'Ingresa un correo válido';

  @override
  String get errContrasenaDebil => 'Mínimo 8 caracteres, con letras y números';

  @override
  String get errContrasenasNoCoinciden => 'Las contraseñas no coinciden';

  @override
  String get errCodigoIncompleto => 'Ingresa los 6 dígitos';

  @override
  String get errGenero => 'Selecciona tu género';

  @override
  String get errFechaNacimiento => 'Selecciona tu fecha de nacimiento';

  @override
  String get errCredenciales =>
      'Revisa tu correo y contraseña. Si creaste tu cuenta con Google o Apple, usa el botón de ese proveedor para iniciar sesión.';

  @override
  String get errCodigoInvalido => 'El código es incorrecto';

  @override
  String get errCodigoExpirado => 'El código expiró. Solicita uno nuevo';

  @override
  String get errDemasiadosIntentos => 'Demasiados intentos. Intenta más tarde';

  @override
  String get errSinConexion => 'Sin conexión. Revisa tu internet';

  @override
  String get errNoDisponible => 'No disponible por ahora';

  @override
  String get errRegistro => 'No pudimos completar el registro';

  @override
  String get errDesconocido => 'Ocurrió un error. Intenta de nuevo';

  @override
  String holaNombre(String nombre) {
    return '¡Hola, $nombre!';
  }

  @override
  String get esUnGustoTenerteAqui => 'Es un gusto tenerte aquí';

  @override
  String get unaIglesiaUnaFamilia => 'Una iglesia, una sola familia';

  @override
  String get heroDescripcion =>
      'Conectando personas, compartiendo el evangelio y sirviendo a nuestra comunidad.';

  @override
  String get accesoBiblia => 'Biblia';

  @override
  String get accesoBoletin => 'Boletín';

  @override
  String get accesoOfrendar => 'Ofrendar';

  @override
  String get accesoOraciones => 'Oraciones';

  @override
  String get proximoEvento => 'Próximo evento';

  @override
  String get noticias => 'Novedades';

  @override
  String get buscar => 'Buscar';

  @override
  String get proximos => 'Próximos';

  @override
  String get pasados => 'Pasados';

  @override
  String get predicaAbrirSoundCloud => 'Abre en SoundCloud';

  @override
  String get predicaFuenteSoundCloud => 'Fuente: SoundCloud';

  @override
  String get predicaErrorSoundCloud => 'No se pudo abrir SoundCloud.';

  @override
  String get serie => 'Serie';

  @override
  String minutos(int n) {
    return '$n min';
  }

  @override
  String get categoriaDiscipulado => 'Discipulado';

  @override
  String get categoriaNuevasGeneraciones => 'Nuevas generaciones';

  @override
  String get sobreEsteMinisterio => 'Sobre este ministerio';

  @override
  String get ministerioEdades => 'Edades';

  @override
  String get ministerioReuniones => 'Reuniones';

  @override
  String get ministerioLugar => 'Lugar';

  @override
  String get unirme => 'Unirme';

  @override
  String get proximosEventos => 'Próximos eventos';

  @override
  String get loMasReciente => 'Lo más reciente';

  @override
  String get peticionesTitulo => 'Peticiones de oración';

  @override
  String get peticionesDescripcion =>
      'Únete en oración por las necesidades de nuestra comunidad. Dios escucha cada petición.';

  @override
  String get agregarPeticion => 'Agregar petición';

  @override
  String get misPeticionesTitulo => 'Mis peticiones de oración';

  @override
  String get misPeticionesDescripcion =>
      'A los 14 días archivamos tu petición y eliminamos sus comentarios y respuestas. Un año después eliminamos la petición.';

  @override
  String get activas => 'Activas';

  @override
  String get inactivas => 'Archivadas';

  @override
  String get solicitudOracion => 'Solicitud de oración';

  @override
  String get solicitudOracionDescripcion =>
      '¿Tienes una petición especial? Nos encantaría orar por ti';

  @override
  String get publicarAnonima => 'Publicar de forma anónima';

  @override
  String get tuPeticion => 'Tu petición de oración';

  @override
  String get anonimo => 'Anónimo';

  @override
  String get enviar => 'Enviar';

  @override
  String get peticionEnviada => 'Tu petición fue enviada.';

  @override
  String get notificacionesSinLeer => 'Notificaciones sin leer';

  @override
  String get notificacionesTitulo => 'Notificaciones';

  @override
  String get filtroTodas => 'Todas';

  @override
  String get filtroEventos => 'Eventos';

  @override
  String get filtroAnuncios => 'Anuncios';

  @override
  String get filtroMinisterios => 'Ministerios';

  @override
  String get ofrendasTitulo => 'Ofrendas';

  @override
  String get ofrendasApoyar => '¿Qué te gustaría apoyar?';

  @override
  String get ofrendasApoyarDescripcion =>
      'Selecciona una iniciativa de la iglesia.';

  @override
  String get ofrendaBuenSamaritano => 'Buen Samaritano';

  @override
  String get ofrendaBuenSamaritanoDesc =>
      'Apoyando a las familias que más lo necesitan.';

  @override
  String get ofrendaCasaNueva => 'Casa Nueva';

  @override
  String get ofrendaCasaNuevaDesc => 'Ayuda a construir nuestro nuevo templo.';

  @override
  String get ofrendaMisiones => 'Misiones';

  @override
  String get ofrendaMisionesDesc =>
      'Haz que el mensaje de redención llegue más allá de las fronteras.';

  @override
  String get ofrendaOtro => 'Otro';

  @override
  String get ofrendaOtroDesc =>
      'Colaboras con el mantenimiento del templo y/o cualquiera de las otras causas.';

  @override
  String get banco => 'Banco';

  @override
  String get monto => 'Monto';

  @override
  String get otro => 'Otro';

  @override
  String get donarAhora => 'Donar ahora';

  @override
  String get otrasFormasDeOfrendar => 'Otras formas de ofrendar';

  @override
  String get transferencia => 'Transferencia';

  @override
  String get cuentaNumero => 'Cuenta';

  @override
  String get cuentaCliente => 'Cuenta cliente';

  @override
  String get cuentaIban => 'Cuenta IBAN';

  @override
  String get concepto => 'Concepto';

  @override
  String get beneficiario => 'Nombre';

  @override
  String get colones => 'Colones';

  @override
  String get dolares => 'Dólares';

  @override
  String get cerrar => 'Cerrar';

  @override
  String get libros => 'Libros';

  @override
  String get sinContenido => 'Por ahora no hay contenido.';

  @override
  String get miPerfil => 'Mi perfil';

  @override
  String get misPeticionesOracion => 'Mis peticiones de oración';

  @override
  String get configuracion => 'Configuración';

  @override
  String get ayuda => 'Ayuda';

  @override
  String get informacionApp => 'Información de la aplicación';

  @override
  String get otrasOpciones => 'Otras opciones';

  @override
  String get editarFoto => 'Editar foto';

  @override
  String get seleccionarGaleria => 'Seleccionar de la galería';

  @override
  String get tomarFoto => 'Tomar foto';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get guardar => 'Guardar';

  @override
  String get guardarCambios => 'Guardar cambios';

  @override
  String get cambiarNombreVisible => 'Cambiar nombre';

  @override
  String get cambiarCorreo => 'Cambiar correo electrónico';

  @override
  String get cambiarTelefono => 'Cambiar número telefónico';

  @override
  String get cambiarFechaNacimiento => 'Cambiar fecha de nacimiento';

  @override
  String get seleccionarGenero => 'Seleccionar género';

  @override
  String get nombreVisible => 'Nombre visible';

  @override
  String get correoElectronicoLabel => 'Correo electrónico';

  @override
  String get telefonoLabel => 'Teléfono';

  @override
  String get fechaNacimientoLabel => 'Fecha de nacimiento';

  @override
  String get generoLabel => 'Género';

  @override
  String get nombreSePuedeCambiar =>
      'El nombre se puede cambiar únicamente 2 veces';

  @override
  String get cerrarSesionTitulo => '¿Seguro que deseas cerrar sesión?';

  @override
  String get cerrarSesionDesc =>
      'Tu sesión se cerrará en este dispositivo. Podrás volver a iniciar sesión cuando lo desees.';

  @override
  String get aceptar => 'Aceptar';

  @override
  String get informacion => 'Información';

  @override
  String get politicasPrivacidad => 'Políticas de privacidad';

  @override
  String get terminosCondiciones => 'Términos y condiciones';

  @override
  String get cambioGuardado => 'Cambio guardado correctamente.';

  @override
  String get sinFotoUrl => 'Sin foto de perfil';

  @override
  String get editarPerfil => 'Editar perfil';

  @override
  String get notificaciones => 'Notificaciones';

  @override
  String get seguridad => 'Seguridad';

  @override
  String get idioma => 'Idioma';

  @override
  String get apariencia => 'Apariencia';

  @override
  String get informacionFamiliar => 'Información Familiar';

  @override
  String get notifGenerales => 'Notificaciones generales';

  @override
  String get notifGeneralesDesc =>
      'Recordatorios, anuncios y novedades de la iglesia.';

  @override
  String get notifEventos => 'Eventos y actividades';

  @override
  String get notifEventosDesc => 'Reuniones, ministerios y eventos especiales.';

  @override
  String get notifNoticias => 'Noticias y contenido';

  @override
  String get notifNoticiasDesc =>
      'Artículos, versículo del día y publicaciones.';

  @override
  String get eligeNotificaciones =>
      'Elige qué notificaciones quieres recibir y cómo quieres recibirlas.';

  @override
  String get administraSeguridad => 'Administra la seguridad de tu cuenta.';

  @override
  String get cambiarContrasenaLabel => 'Contraseña';

  @override
  String get dosPasosLabel => 'Autenticación en dos pasos';

  @override
  String get dosPasosDesc => 'Añade una capa extra de seguridad';

  @override
  String get sesionesActivas => 'Sesiones activas';

  @override
  String get sesionesActivasDesc =>
      'Revisa los dispositivos donde iniciaste sesión.';

  @override
  String get seleccionaIdioma => 'Selecciona el idioma de la aplicación.';

  @override
  String get espanol => 'Español';

  @override
  String get ingles => 'English';

  @override
  String get personalizaApariencia =>
      'Personaliza el aspecto de la aplicación.';

  @override
  String get tema => 'Tema';

  @override
  String get claro => 'Claro';

  @override
  String get oscuro => 'Oscuro';

  @override
  String get sistema => 'Sistema';

  @override
  String get coloresAcento => 'Colores de acento';

  @override
  String get coloresAcentoDesc =>
      'Elige el color principal para elementos activos';

  @override
  String get tamanoTexto => 'Tamaño de texto';

  @override
  String get tamanoTextoDesc => 'Ajusta el tamaño del texto en la app';

  @override
  String get pequeno => 'Pequeño';

  @override
  String get normal => 'Normal';

  @override
  String get grande => 'Grande';

  @override
  String get gestionaFamilia => 'Gestiona la información de tu familia';

  @override
  String get miembrosFamilia => 'Miembros de la familia';

  @override
  String get miembrosFamiliaDesc =>
      'Ver, agregar y editar la información de los miembros';

  @override
  String get direccion => 'Dirección';

  @override
  String get direccionDesc => 'La dirección de tu hogar';

  @override
  String get contactoEmergencia => 'Contacto de emergencia';

  @override
  String get contactoEmergenciaDesc =>
      'Información de contacto en caso de emergencia';

  @override
  String get provincia => 'Provincia';

  @override
  String get canton => 'Cantón';

  @override
  String get distrito => 'Distrito';

  @override
  String get nombre2 => 'Nombre';

  @override
  String get relacion => 'Relación';

  @override
  String get agregarMiembro => 'Agregar miembro';

  @override
  String get padreLabel => 'Padre de familia';

  @override
  String get hijoLabel => 'Hijo/a';

  @override
  String get cartago => 'Cartago';

  @override
  String get paraiso => 'Paraíso';

  @override
  String get panelLider => 'Panel del líder';

  @override
  String get tusMinisterios => 'Tus ministerios';

  @override
  String get sinMinisteriosAsignados => 'No tienes ministerios asignados.';

  @override
  String get verPanelMinisterio => 'Gestionar ministerio';

  @override
  String get miembrosActivos => 'Miembros activos';

  @override
  String get reunionesRegistradas => 'Reuniones';

  @override
  String get solicitudesPendientes => 'Solicitudes pendientes';

  @override
  String get aprobar => 'Aprobar';

  @override
  String get rechazar => 'Rechazar';

  @override
  String get nuevoMiembroMinisterio => 'Agregar miembro';

  @override
  String get tipoMiembro => 'Tipo de miembro';

  @override
  String get adulto => 'Adulto';

  @override
  String get menor => 'Menor de edad';

  @override
  String get asistenciaMinisterio => 'Asistencia';

  @override
  String get nuevaReunion => 'Nueva reunión';

  @override
  String get tituloReunion => 'Nombre de la reunión';

  @override
  String get sinReuniones => 'Todavía no hay reuniones registradas.';

  @override
  String get presentes => 'Presentes';

  @override
  String get ausentes => 'Ausentes';

  @override
  String get justificacion => 'Motivo de ausencia (opcional)';

  @override
  String get guardarAsistencia => 'Guardar asistencia';

  @override
  String get asistenciaGuardada => 'La asistencia se guardó correctamente.';

  @override
  String get eventosMinisterio => 'Eventos del ministerio';

  @override
  String get nuevoEventoMinisterio => 'Crear evento';

  @override
  String get sinEventosMinisterio =>
      'Todavía no hay eventos para este ministerio.';

  @override
  String get fechaEvento => 'Fecha del evento';

  @override
  String get horaInicio => 'Hora de inicio';

  @override
  String get horaFin => 'Hora de cierre';

  @override
  String get cancelarEvento => 'Cancelar evento';

  @override
  String get eventoCancelado => 'El evento se canceló.';

  @override
  String get eventoCreado => 'El evento se creó.';

  @override
  String get detalleEvento => 'Detalle del evento';

  @override
  String get agregarAlCalendario => 'Agregar al calendario';

  @override
  String get errorAbrirCalendario =>
      'No se pudo abrir el calendario. Revisa la app de calendario y sus permisos.';

  @override
  String get elegirProvincia => 'Selecciona la provincia';

  @override
  String get elegirCanton => 'Selecciona el cantón';

  @override
  String get elegirDistrito => 'Selecciona el distrito';

  @override
  String get memAnterior => 'Anterior';

  @override
  String get memSiguiente => 'Siguiente';

  @override
  String get memEnviar => 'Enviar solicitud';

  @override
  String get memSi => 'Sí';

  @override
  String get memNo => 'No';

  @override
  String get memGaleria => 'Galería';

  @override
  String get memFoto => 'Que sea de cerca, no de cuerpo completo.';

  @override
  String get memContacto => 'Lo usaremos para contactarte.';

  @override
  String get memDonde => 'Elige tu provincia, luego el cantón y el distrito.';

  @override
  String get memFecha => 'Escribe el mes y el año (MM/AA).';

  @override
  String get memVarios => 'Puedes elegir uno o varios.';

  @override
  String get memRequerido => 'Completa este paso para continuar.';

  @override
  String get memTelError => 'Escribe los 8 dígitos de tu número.';

  @override
  String get memGracias => '¡Gracias por tu solicitud!';

  @override
  String get memConfirmado =>
      'Recibimos tu solicitud de membresía y confirmamos tu asistencia al evento.';

  @override
  String get memBienvenida => 'Queremos conocerte un poco más';

  @override
  String get memIntroduccion =>
      'Nos gustaría acompañarte en el camino de ser miembro de Cristo Viene. Con estas preguntas podemos conocerte un poco mejor y ponerte en contacto con las personas y ministerios que más te ayuden.';

  @override
  String get memDuracion => 'Toma unos 3 minutos.';

  @override
  String get memCorrecciones =>
      'Puedes regresar y corregir tus respuestas en cualquier momento.';

  @override
  String get memComenzar => 'Comenzar';

  @override
  String get memCivil => 'Estado civil';

  @override
  String get memDesde => 'Asiste desde';

  @override
  String get memBautizo => 'Bautizado en agua';

  @override
  String get memRecibe => 'Recibe discipulado';

  @override
  String get memGrupo => 'Grupos de discipulado';

  @override
  String get memDa => 'Da discipulado';

  @override
  String get memSirve => 'Sirve en ministerio';

  @override
  String get memEquipo => 'Ministerios o equipos';

  @override
  String get memImagen => 'Foto';

  @override
  String get memSeleccion => 'Seleccionados';

  @override
  String get memPregunta0 => 'Cuéntanos, ¿cuál es tu estado civil?';

  @override
  String get memPregunta1 => '¿Cuál es tu número de teléfono móvil?';

  @override
  String get memPregunta2 => '¿Dónde vives?';

  @override
  String get memPregunta3 => '¿Desde cuándo asistes a Cristo Viene?';

  @override
  String get memPregunta4 =>
      '¿Has sido bautizado(a) en agua en una iglesia cristiana evangélica?';

  @override
  String get memPregunta5 => '¿Recibes discipulado?';

  @override
  String get memPregunta6 => '¿En qué grupo(s) de discipulado estás?';

  @override
  String get memPregunta7 => '¿Das discipulado?';

  @override
  String get memPregunta8 => '¿Sirves en algún ministerio o equipo de trabajo?';

  @override
  String get memPregunta9 => '¿En qué ministerio(s) o equipo(s) sirves?';

  @override
  String get memPregunta10 => 'Sube una foto donde se distinga bien tu rostro';

  @override
  String get memPregunta11 => 'Revisa tus respuestas antes de enviar';

  @override
  String get membresia => 'Membresía';

  @override
  String get inscribirmeEvento => 'Confirmar asistencia';

  @override
  String get cancelarInscripcionEvento => 'Cancelar asistencia';

  @override
  String get asistenciaConfirmadaEvento => 'Tu asistencia está confirmada.';

  @override
  String get asistenciaCanceladaEvento => 'Se canceló tu asistencia.';

  @override
  String inscritosEvento(int cantidad) {
    return '$cantidad personas confirmadas';
  }

  @override
  String get eventoNoDisponible => 'Este evento ya no está disponible.';

  @override
  String get horaFinDespuesInicio =>
      'La hora de cierre debe ser posterior al inicio.';

  @override
  String get miembroAgregado => 'El miembro se agregó.';

  @override
  String get miembros => 'Miembros';

  @override
  String get titulo => 'Título';

  @override
  String get descripcion => 'Descripción';

  @override
  String get lugar => 'Lugar';

  @override
  String get ministerioActivo => 'Ministerio activo';

  @override
  String get ministerioInactivo => 'Ministerio inactivo';

  @override
  String get solicitudAprobada => 'La solicitud fue aprobada.';

  @override
  String get miembroRemovido => 'El miembro fue removido.';

  @override
  String get errorCargarGestion =>
      'No se pudieron cargar los datos. Revisa tu conexión y permisos.';

  @override
  String get errorGuardarGestion =>
      'No se pudo guardar el cambio. Inténtalo de nuevo.';

  @override
  String get confirmarAccion => '¿Quieres continuar con esta acción?';

  @override
  String get perfilSinMinisterio =>
      'Tu cuenta de líder todavía no tiene un ministerio asignado.';

  @override
  String get panelEditor => 'Panel del editor';

  @override
  String get misPublicaciones => 'Mis publicaciones';

  @override
  String get crearPublicacion => 'Crear publicación';

  @override
  String get todosEstados => 'Todas';

  @override
  String get estadoBorrador => 'Borrador';

  @override
  String get estadoEnRevision => 'En revisión';

  @override
  String get estadoPublicada => 'Publicada';

  @override
  String get editarBorrador => 'Editar borrador';

  @override
  String get solicitarCambio => 'Solicitar cambio';

  @override
  String get cancelarRevision => 'Cancelar revisión';

  @override
  String get enviarRevision => 'Enviar a revisión';

  @override
  String get guardarBorrador => 'Guardar borrador';

  @override
  String get sinPublicacionesEditor => 'Todavía no tienes publicaciones.';

  @override
  String get motivoRechazo => 'Motivo del rechazo';

  @override
  String get imagenPortadaUrl => 'URL de imagen de portada (opcional)';

  @override
  String get categoriaBoletin => 'Categoría';

  @override
  String get sinCategoria => 'Sin categoría';

  @override
  String get categoriaGeneral => 'General';

  @override
  String get cambioEnRevision => 'La solicitud de cambio se envió a revisión.';

  @override
  String get publicacionGuardada => 'El borrador se guardó.';

  @override
  String get publicacionEnviada => 'La publicación se envió a revisión.';

  @override
  String get revisionCancelada => 'La revisión se canceló y volvió a borrador.';

  @override
  String get errorEditor =>
      'No se pudo completar la operación. Revisa tu conexión y permisos.';

  @override
  String get lecturaEditor =>
      'Las publicaciones en revisión no se pueden editar. Puedes cancelar la revisión para volver a borrador.';

  @override
  String get detallesPublicacion => 'Contenido de la publicación';

  @override
  String get elegirPortada => 'Seleccionar portada';

  @override
  String get imagenDemasiadoGrande =>
      'La imagen no se pudo reducir al límite de 500 KB.';

  @override
  String get errorProcesarImagen =>
      'No se pudo procesar la imagen seleccionada.';

  @override
  String get adminResumen => 'Resumen';

  @override
  String get adminUsuarios => 'Usuarios';

  @override
  String get memRespuestas => 'Ver respuestas';

  @override
  String get memRegistro => 'Fecha de registro';

  @override
  String get memActualizacion => 'Última actualización';

  @override
  String get memEvento => 'Evento de inscripción';

  @override
  String get memHistorial => 'Historial de formularios';

  @override
  String get memBuscar => 'Buscar por nombre, correo o teléfono';

  @override
  String get memVacio => 'Sin resultados';

  @override
  String get memFiltrar => 'Filtrar por fecha';

  @override
  String get memLimpiar => 'Limpiar filtros';

  @override
  String get memRecuperado =>
      'Ficha recuperada · Fecha de última actualización disponible';

  @override
  String get memActualizar => 'Actualizar';

  @override
  String get memFormulario => 'Formulario enviado';

  @override
  String get adminMinisterios => 'Ministerios';

  @override
  String get adminBoletin => 'Boletín';

  @override
  String get adminEventos => 'Eventos';

  @override
  String get adminFinanzas => 'Ofrendas y cuentas';

  @override
  String get adminCategorias => 'Categorías';

  @override
  String get adminAuditoria => 'Auditoría';

  @override
  String get adminLegal => 'Legal';

  @override
  String get rolUsuario => 'Usuario';

  @override
  String get rolLider => 'Líder';

  @override
  String get rolEditor => 'Editor';

  @override
  String get rolAdmin => 'Administrador';

  @override
  String get activo => 'Activo';

  @override
  String get desactivado => 'Desactivado';

  @override
  String get crearMinisterio => 'Crear ministerio';

  @override
  String get editarMinisterio => 'Editar ministerio';

  @override
  String get asignarLider => 'Asignar líder';

  @override
  String get sinLider => 'Sin líder asignado';

  @override
  String get desactivar => 'Desactivar';

  @override
  String get desactivarMinisterio => 'Desactivar ministerio';

  @override
  String get crearEvento => 'Crear evento';

  @override
  String get editarEvento => 'Editar evento';

  @override
  String get iniciativas => 'Iniciativas';

  @override
  String get bancos => 'Bancos SINPE';

  @override
  String get ofrendas => 'Ofrendas recibidas';

  @override
  String get crearIniciativa => 'Crear iniciativa';

  @override
  String get editarIniciativa => 'Editar iniciativa';

  @override
  String get crearBanco => 'Agregar banco';

  @override
  String get editarBanco => 'Editar banco';

  @override
  String get crearCategoria => 'Agregar categoría';

  @override
  String get editarCategoria => 'Editar categoría';

  @override
  String get numeroCuenta => 'Número de cuenta';

  @override
  String get nombreCorto => 'Nombre corto';

  @override
  String get numeroSinpe => 'Número SINPE';

  @override
  String get iban => 'IBAN';

  @override
  String get moneda => 'Moneda (CRC/USD)';

  @override
  String get tipoCategoria => 'Tipo de categoría';

  @override
  String get boletinEnRevision => 'Publicaciones por revisar';

  @override
  String get publicacionesPublicadas => 'Publicaciones publicadas';

  @override
  String get aprobarPublicacion => 'Aprobar y publicar';

  @override
  String get rechazarPublicacion => 'Rechazar';

  @override
  String get archivarPublicacion => 'Archivar publicación';

  @override
  String get totalUsuarios => 'Usuarios cargados (máx. 100)';

  @override
  String get eventosActivos => 'Eventos activos';

  @override
  String get sinDatosAdmin => 'No hay registros para mostrar.';

  @override
  String get confirmarDesactivar => '¿Quieres desactivar este registro?';

  @override
  String get sinLogsAdmin => 'Todavía no hay registros de auditoría.';

  @override
  String get legalHostingPendiente =>
      'Los textos legales se sirven desde Firebase Hosting. El editor y despliegue de esas versiones se conectarán cuando quede configurado Hosting.';

  @override
  String get crearUsuarioEnAuth =>
      'Las cuentas de usuario se crean con el flujo verificado de registro. Para crear cuentas manualmente, usa Firebase Authentication.';

  @override
  String get ministerioEdadMinima => 'Edad mínima';

  @override
  String get ministerioEdadMaxima => 'Edad máxima';

  @override
  String get ministerioEdadInvalida =>
      'Ingresa un rango válido de 0 a 120 años.';

  @override
  String get elegirLogoMinisterio => 'Seleccionar logo';

  @override
  String get formatosImagenSubida =>
      'Selecciona un archivo JPG, PNG o WebP de hasta 12 MB.';

  @override
  String get cargarMasPredicas => 'Cargar más';
}
