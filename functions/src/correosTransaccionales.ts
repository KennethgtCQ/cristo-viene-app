import {DocumentData, getFirestore, Timestamp} from "firebase-admin/firestore";
import {onDocumentUpdated, onDocumentWritten} from "firebase-functions/v2/firestore";
import {plantillaCorreo} from "./plantillasCorreo";
import {enviar, aviso, formatoFecha, opciones, reciente, texto, zona} from "./envioCorreo";

function completo(p: DocumentData) {
  return p.activo === true && !!texto(p.nombre) && !!texto(p.primerApellido)
    && ["hombre", "mujer"].includes(p.genero) && !!p.fechaNacimiento;
}

export const correoCuenta = onDocumentUpdated({
  ...opciones, document: "usuarios/{uid}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const {uid} = event.params;
  const antes = event.data.before.data();
  const perfil = event.data.after.data();
  const estado = perfil.estadoRegistro;
  if (antes.estadoRegistro === estado && typeof antes.activo === "boolean"
      && typeof perfil.activo === "boolean" && antes.activo !== perfil.activo
      && (!estado || estado === "adulto" || estado === "aprobado")) {
    const actual = await event.data.after.ref.get();
    if (!actual.exists || actual.get("activo") !== perfil.activo) return;
    const activa = perfil.activo;
    await enviar(uid, event.id, activa ? "Cuenta reactivada" : "Cuenta desactivada",
      correo => aviso(activa ? "cuenta-reactivada" : "cuenta-desactivada", {
        correo, nombre: texto(perfil.nombre) || "usuario", fecha: formatoFecha.format(new Date(event.time)),
      }));
    return;
  }
  const aprobada = antes.estadoRegistro === "revision" && estado === "aprobado";
  const rechazada = ["correo", "revision"].includes(antes.estadoRegistro) && estado === "rechazado";
  if (aprobada || rechazada) {
    const actual = await event.data.after.ref.get();
    if (!actual.exists || actual.get("estadoRegistro") !== estado) return;
    const asunto = aprobada ? "Registro aprobado" : "Registro no aprobado";
    await enviar(uid, "registro/" + event.id, asunto, correo => ({
      ...plantillaCorreo(aprobada ? "registro-aprobado" : "registro-rechazado", {correo}),
      text: aprobada ? "Tu cuenta está activa. Abre Cristo Viene en tu teléfono para continuar."
        : "Tu solicitud de registro fue rechazada. Puedes enviar otra solicitud a tu responsable desde la app.",
    }));
  }
  if (!["adulto", "aprobado"].includes(estado) || !completo(perfil) || completo(antes)) return;
  const marca = event.data.after.ref.collection("resumen").doc("bienvenida");
  if ((await marca.get()).exists) return;
  const nombre = texto(perfil.nombre);
  const enviado = await enviar(uid, "bienvenida/" + uid, "Te damos la bienvenida", correo => ({
    ...plantillaCorreo("bienvenida", {correo, nombre}),
    text: "Te damos la bienvenida, " + nombre + ". Tu cuenta está activa. Abre Cristo Viene para conocer los ministerios, eventos y prédicas.",
  }));
  if (enviado) await marca.set({enviadoEn: Timestamp.now()});
});

export const correoRevisionBoletin = onDocumentUpdated({
  ...opciones, document: "boletin/{id}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const antes = event.data.before.data();
  const post = event.data.after.data();
  if (antes.estado !== "enRevision" || !["publicada", "borrador"].includes(post.estado)
      || !post.idAdminAprobador || !texto(post.idAutor)
      || !(post.fechaAprobacion instanceof Timestamp)
      || (antes.fechaAprobacion instanceof Timestamp && post.fechaAprobacion.isEqual(antes.fechaAprobacion))) return;
  const titulo = texto(post.titulo) || "Publicación del boletín";
  const fecha = formatoFecha.format(post.fechaAprobacion.toDate());
  const motivo = texto(post.motivoRechazo) || "Consulta con el equipo de revisión antes de reenviar tu publicación.";
  if (post.estado === "publicada") {
    await enviar(post.idAutor, event.id, "Publicación aprobada", correo => ({
      ...plantillaCorreo("publicacion-aprobada", {
        correo, titulo_publicacion: titulo, fecha_publicacion: fecha,
      }),
      text: "Tu publicación «" + titulo + "» fue aprobada el " + fecha + " y ya está disponible en el boletín.",
    }));
  } else {
    await enviar(post.idAutor, event.id, "Cambios solicitados en tu publicación", correo => ({
      ...plantillaCorreo("publicacion-rechazada", {
        correo, titulo_publicacion: titulo, fecha_revision: fecha, motivo,
      }),
      text: "«" + titulo + "» volvió a borradores el " + fecha + ".\n\n" + motivo +
        "\n\nCorrige el borrador en el editor del boletín y vuelve a enviarlo a revisión.",
    }));
  }
});

export const correoInvitacionFamiliar = onDocumentWritten({
  ...opciones, document: "familias/{id}/invitaciones/{uid}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const inv = event.data.after.data();
  const previa = event.data.before.data();
  if (previa?.estado === "pendiente" && inv && ["aceptada", "rechazada"].includes(inv.estado)
      && inv.idInvitado === event.params.uid && texto(inv.idInvitador)) {
    const db = getFirestore();
    const [actual, familia, autor, invitado] = await db.getAll(event.data.after.ref,
      db.collection("familias").doc(event.params.id), db.collection("usuarios").doc(inv.idInvitador),
      db.collection("usuarios").doc(event.params.uid));
    if (!actual.updateTime?.isEqual(event.data.after.updateTime!) || !familia.exists || !autor.get("activo")) return;
    const aceptada = inv.estado === "aceptada";
    await enviar(inv.idInvitador, event.id, aceptada ? "Invitación familiar aceptada" : "Invitación familiar rechazada",
      correo => aviso(aceptada ? "familia-invitacion-aceptada" : "familia-invitacion-rechazada", {
        correo, nombre: texto(autor.get("nombre")) || "usuario",
        nombre_invitado: texto(invitado.get("nombre")) || "La persona invitada",
        nombre_familia: texto(familia.get("nombre")) || "Mi familia",
        fecha_respuesta: formatoFecha.format(new Date(event.time)),
      }));
    return;
  }
  if (inv?.estado !== "pendiente" || !(inv.expiraEn instanceof Timestamp)
      || inv.expiraEn.toMillis() <= Date.now() || inv.idInvitado !== event.params.uid) return;
  if (previa?.estado === "pendiente" && previa.expiraEn instanceof Timestamp
      && previa.expiraEn.toMillis() > Date.parse(event.time) && previa.idInvitador === inv.idInvitador) return;
  const db = getFirestore();
  const [actual, familia, autor] = await db.getAll(event.data.after.ref,
    db.collection("familias").doc(event.params.id), db.collection("usuarios").doc(inv.idInvitador));
  if (!familia.exists || !autor.exists || actual.get("estado") !== "pendiente"
      || actual.get("idInvitador") !== inv.idInvitador) return;
  const nombre = texto(autor.get("nombre")) || "Un familiar";
  const grupo = texto(familia.get("nombre")) || "Mi familia";
  const fecha = formatoFecha.format(actual.get("expiraEn").toDate());
  await enviar(event.params.uid, event.id, "Invitación familiar", correo => ({
    ...plantillaCorreo("invitacion-familiar", {
      correo, nombre_invitante: nombre, nombre_familia: grupo, fecha_expiracion: fecha,
    }),
    text: nombre + " te invitó a la familia " + grupo + ". Abre Configuración → Información Familiar para responder. La invitación vence el " + fecha + ".",
  }));
});

export const correoAsistenciaEvento = onDocumentWritten({
  ...opciones, document: "eventos/{id}/asistentes/{uid}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const antes = event.data.before.data()?.estado;
  const estado = event.data.after.data()?.estado;
  const cancelada = antes === "confirmado" && estado === "cancelado";
  if (!cancelada && (estado !== "confirmado" || antes === "confirmado")) return;
  const db = getFirestore();
  const {id, uid} = event.params;
  const [actual, evento, usuario] = await db.getAll(event.data.after.ref,
    db.collection("eventos").doc(id), db.collection("usuarios").doc(uid));
  if (!actual.updateTime?.isEqual(event.data.after.updateTime!) || evento.get("activo") !== true
      || usuario.get("activo") !== true) return;
  const fecha = evento.get("fecha");
  if (!(fecha instanceof Timestamp)) return;
  const dia = fecha.toDate();
  const formato = (opciones: Intl.DateTimeFormatOptions) =>
    dia.toLocaleDateString("es-CR", {...opciones, timeZone: zona});
  const nombre = texto(usuario.get("nombre"));
  const titulo = texto(evento.get("titulo")) || "Evento de Cristo Viene";
  const inicio = texto(evento.get("horaInicio"));
  const fin = texto(evento.get("horaFin"));
  const lugar = texto(evento.get("lugar")) || "Lugar por confirmar";
  const horario = [inicio, fin].filter(Boolean).join(" – ") || "Horario por confirmar";
  const fechaEvento = formatoFecha.format(dia);
  if (cancelada) {
    await enviar(uid, event.id, "Cancelación de asistencia", correo => aviso("evento-asistencia-cancelada", {
      correo, nombre, nombre_evento: titulo, fecha_evento: fechaEvento, horario, lugar_evento: lugar,
    }));
    return;
  }
  await enviar(uid, event.id, "Asistencia confirmada", correo => ({
    ...plantillaCorreo("confirmacion-evento", {
      correo, nombre, nombre_evento: titulo, fecha_evento: fechaEvento,
      dia_semana: formato({weekday: "long"}), dia: formato({day: "numeric"}),
      mes: formato({month: "short"}), horario, lugar_evento: lugar,
    }),
    text: "Confirmaste tu asistencia a " + titulo + ". " + fechaEvento + ", " + horario + ". " + lugar + ".",
  }));
});
