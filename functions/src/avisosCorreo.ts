import {setTimeout as esperar} from "node:timers/promises";
import {DocumentData, getFirestore, QueryDocumentSnapshot, Timestamp} from "firebase-admin/firestore";
import {onDocumentUpdated, onDocumentWritten} from "firebase-functions/v2/firestore";
import {aviso, enviar, enviarDireccion, formatoFecha, opciones, reciente, texto, zona} from "./envioCorreo";

const hora = new Intl.DateTimeFormat("es-CR", {timeStyle: "short", timeZone: zona});

function nombreCompleto(datos?: DocumentData) {
  return [texto(datos?.nombre), texto(datos?.primerApellido)].filter(Boolean).join(" ");
}

async function administradores(notificar: (uid: string, nombre: string) => Promise<boolean>) {
  const admins = await getFirestore().collection("usuarios").where("idRol", "==", "admin")
    .where("activo", "==", true).select("nombre").get();
  for (const admin of admins.docs) {
    try {
      await notificar(admin.id, texto(admin.get("nombre")) || "administrador");
    } catch {
      console.error("No se pudo entregar un aviso administrativo");
    }
  }
}

export async function avisarCambioContrasena(uid: string, idOtp: string) {
  const perfil = await getFirestore().collection("usuarios").doc(uid).get();
  const ahora = new Date();
  await enviar(uid, "contrasena/" + idOtp, "Tu contraseña se actualizó", correo =>
    aviso("contrasena-modificada", {
      correo, nombre: texto(perfil.get("nombre")) || "usuario",
      fecha: formatoFecha.format(ahora), hora: hora.format(ahora),
    }));
}

export const correoAutorizacionRecibida = onDocumentUpdated({
  ...opciones, document: "autorizacionesParentales/{uid}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const anterior = event.data.before.data();
  const solicitud = event.data.after.data();
  if (anterior.estado !== "correo" || solicitud.estado !== "revision"
      || !anterior.correoResponsable || anterior.correoResponsable !== solicitud.correoResponsable
      || anterior.idSolicitud !== solicitud.idSolicitud) return;
  const correo = solicitud.correoResponsable;
  const fecha = new Date(event.time);
  const fecha_solicitud = formatoFecha.format(fecha);
  // El enlace enviado a esta dirección ya fue usado para autorizar el registro.
  const recibo = enviarDireccion(correo, "responsable/" + event.id, "Recibimos tu autorización",
    aviso("autorizacion-recibida", {
      correo, nombre_responsable: texto(solicitud.nombreResponsable) || "responsable",
      fecha: fecha_solicitud, hora: hora.format(fecha),
    }));
  const pendientes = async () => {
    const actual = await event.data!.after.ref.get();
    if (actual.get("estado") !== "revision" || actual.get("idSolicitud") !== solicitud.idSolicitud) return;
    await administradores((uid, nombre_administrador) =>
      enviar(uid, event.id + "/" + uid, "Autorización pendiente de revisión", correo =>
        aviso("autorizacion-pendiente-revision", {correo, nombre_administrador, fecha_solicitud})));
  };
  await Promise.all([recibo, pendientes()]);
});

// Las modificaciones pueden crearse directamente en revisión.
export const correoPublicacionPendiente = onDocumentWritten({
  ...opciones, document: "boletin/{id}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const post = event.data.after.data();
  if (post?.estado !== "enRevision" || event.data.before.data()?.estado === "enRevision"
      || !texto(post.idAutor)) return;
  const db = getFirestore();
  const [actual, editor] = await db.getAll(event.data.after.ref, db.collection("usuarios").doc(post.idAutor));
  if (actual.get("estado") !== "enRevision" || !editor.get("activo")) return;
  await administradores((uid, nombre_administrador) =>
    enviar(uid, event.id + "/" + uid, "Publicación pendiente de revisión", correo =>
      aviso("publicacion-pendiente", {
        correo, nombre_administrador, nombre_editor: nombreCompleto(editor.data()) || "Editor",
        titulo_publicacion: texto(post.titulo) || "Publicación del boletín",
        tipo_solicitud: post.esSolicitudCambio ? "Modificación" : "Nueva publicación",
        fecha_solicitud: formatoFecha.format(new Date(event.time)),
      })));
});

export const correoOfrendaConfirmada = onDocumentUpdated({
  ...opciones, document: "ofrendas/{id}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const aporte = event.data.after.data();
  if (event.data.before.get("estado") !== "pendiente" || aporte.estado !== "confirmada"
      || !(aporte.fechaConfirmacion instanceof Timestamp) || !Number.isSafeInteger(aporte.monto)
      || aporte.monto <= 0 || aporte.moneda !== "CRC" || !aporte.idUsuario || !aporte.idIniciativa) return;
  const db = getFirestore();
  const [persona, iniciativa] = await db.getAll(db.collection("usuarios").doc(aporte.idUsuario),
    db.collection("iniciativas").doc(aporte.idIniciativa));
  if (!persona.exists) return;
  await enviar(aporte.idUsuario, event.id, "Ofrenda confirmada", correo => aviso("ofrenda-confirmada", {
    correo, nombre: texto(persona.get("nombre")) || "usuario",
    nombre_iniciativa: texto(iniciativa.get("nombre")) || "Ofrenda",
    monto: new Intl.NumberFormat("es-CR", {style: "currency", currency: "CRC", maximumFractionDigits: 0})
      .format(aporte.monto),
    moneda: aporte.moneda, fecha_confirmacion: formatoFecha.format(aporte.fechaConfirmacion.toDate()),
  }));
});

function reunion(m: DocumentData) {
  return {
    horario: texto(m.horario) || "Horario por confirmar",
    lugar: texto(m.lugar) || "Lugar por confirmar",
  };
}

export const correoLiderMinisterio = onDocumentWritten({
  ...opciones, document: "ministerios/{id}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const m = event.data.after.data();
  const antes = event.data.before.data();
  if (!m?.activo || !texto(m.idLider) || (antes?.activo && antes.idLider === m.idLider)) return;
  const [actual, lider] = await getFirestore().getAll(event.data.after.ref,
    getFirestore().collection("usuarios").doc(m.idLider));
  if (!actual.get("activo") || actual.get("idLider") !== m.idLider
      || !lider.get("activo") || lider.get("idRol") !== "lider") return;
  await enviar(m.idLider, event.id, "Te asignaron un ministerio", correo => aviso("ministerio-nuevo-lider", {
    correo, nombre: texto(lider.get("nombre")) || "líder", nombre_ministerio: texto(m.nombre),
    descripcion_ministerio: texto(m.descripcion) || "Consulta los detalles en la app.", ...reunion(m),
  }));
});

export const correoUnionMinisterio = onDocumentWritten({
  ...opciones, document: "ministerios/{id}/miembros/{uid}",
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const {id, uid} = event.params;
  const antes = event.data.before.data()?.estado;
  const miembro = event.data.after.data();
  if (!miembro || miembro.idUsuario !== uid || miembro.estado === antes) return;
  const solicitud = miembro.estado === "pendiente" && (!antes || antes === "removido");
  const decision = antes === "pendiente" && ["activo", "removido"].includes(miembro.estado);
  if (!solicitud && !decision) return;
  const db = getFirestore();
  const [ministerio, actual] = await db.getAll(db.collection("ministerios").doc(id), event.data.after.ref);
  const m = ministerio.data();
  if (!m?.activo || actual.get("estado") !== miembro.estado) return;
  const lider = texto(m.idLider) ? await db.collection("usuarios").doc(m.idLider).get() : null;
  const nombre_ministerio = texto(m.nombre);
  const nombre_lider = nombreCompleto(lider?.data()) || "Equipo del ministerio";
  if (solicitud) {
    if (!lider?.get("activo") || lider.get("idRol") !== "lider") return;
    await enviar(lider.id, event.id, "Nueva solicitud de ingreso", correo => aviso("ministerio-solicitud", {
      correo, nombre_lider, nombre_ministerio, nombre_solicitante: nombreCompleto(miembro) || "Usuario",
      fecha_solicitud: formatoFecha.format(new Date(event.time)),
    }));
    return;
  }
  const nombre = texto(miembro.nombre) || "usuario";
  if (miembro.estado === "activo") {
    await enviar(uid, event.id, "Solicitud aprobada", correo =>
      aviso("ministerio-aprobada", {correo, nombre, nombre_lider, nombre_ministerio, ...reunion(m)}));
  } else {
    await enviar(uid, event.id, "Sobre tu solicitud de ingreso", correo =>
      aviso("ministerio-rechazada", {correo, nombre, nombre_lider, nombre_ministerio}));
  }
});

function datosEvento(evento: DocumentData) {
  return {
    nombre_evento: texto(evento.titulo) || "Evento de Cristo Viene",
    fecha_evento: evento.fecha instanceof Timestamp ? formatoFecha.format(evento.fecha.toDate()) : "",
    horario: [texto(evento.horaInicio), texto(evento.horaFin)].filter(Boolean).join(" – ") || "Horario por confirmar",
    lugar_evento: texto(evento.lugar) || "Lugar por confirmar",
  };
}

export const correoCambiosEvento = onDocumentUpdated({
  ...opciones, document: "eventos/{id}", timeoutSeconds: 540,
}, async event => {
  if (!event.data || !reciente(event.time)) return;
  const antes = event.data.before.data();
  const despues = event.data.after.data();
  if (antes.activo !== true) return;
  const cancelado = despues.activo === false;
  const original = datosEvento(antes);
  const datos = datosEvento(despues);
  const etiquetas = {nombre_evento: "Nombre", fecha_evento: "Fecha", horario: "Horario", lugar_evento: "Lugar"};
  const campos = Object.keys(etiquetas) as (keyof typeof etiquetas)[];
  const cambios = campos
    .filter(k => original[k] !== datos[k]).map(k => etiquetas[k] + " anterior: " + original[k]);
  if (!cancelado && !cambios.length) return;
  const ref = event.data.after.ref;
  const actual = await ref.get();
  if (!actual.exists || actual.get("activo") !== despues.activo) return;
  const vigente = datosEvento(actual.data()!);
  if (campos.some(k => vigente[k] !== datos[k])) return;
  const asistentes = ref.collection("asistentes").where("estado", "==", "confirmado");
  let cursor: QueryDocumentSnapshot | undefined;
  while (true) {
    const pagina = await (cursor ? asistentes.startAfter(cursor) : asistentes).limit(40).get();
    for (const asistente of pagina.docs) {
      if (asistente.updateTime.toMillis() > event.data.after.updateTime.toMillis()) continue;
      const usuario = getFirestore().collection("usuarios").doc(asistente.id);
      const [perfil, preferencias] = await getFirestore().getAll(usuario, usuario.collection("preferencias").doc("config"));
      if (!perfil.get("activo") || preferencias.data()?.notificaciones?.eventosYActividades === false) continue;
      const nombre = texto(perfil.get("nombre")) || "usuario";
      try {
        await enviar(usuario.id, event.id + "/" + usuario.id, cancelado ? "Evento cancelado" : "Evento actualizado",
          correo => cancelado
            ? aviso("evento-cancelado", {correo, nombre, ...original})
            : aviso("evento-actualizado", {correo, nombre, ...datos, resumen_cambios: cambios.join(" · ")}));
      } catch {
        console.error("No se pudo enviar un aviso de evento");
      }
      await esperar(500);
    }
    if (pagina.size < 40) break;
    cursor = pagina.docs[pagina.size - 1];
  }
});
