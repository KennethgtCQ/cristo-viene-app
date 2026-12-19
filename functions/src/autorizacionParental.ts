import { createHash, randomBytes } from "node:crypto";
import { FieldValue, getFirestore, Timestamp } from "firebase-admin/firestore";
import { defineString } from "firebase-functions/params";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { resendApiKey, resendFromEmail } from "./configCorreo";
import { plantillaCorreo } from "./plantillasCorreo";

const origen = defineString("AUTORIZACION_PARENTAL_ORIGEN", { default: "" });
const autorizaciones = "autorizacionesParentales";
const hora = 3600000;
const horasEnlace = 48;
const versionConsentimiento = "1";
const relaciones = ["madre", "padre", "representante legal"];
const verificaciones = ["presencial", "contacto verificado"];

function hash(valor: string): string {
  return createHash("sha256").update(valor).digest("hex");
}

function correoValido(valor: unknown): string | null {
  const correo = typeof valor === "string" ? valor.trim().toLowerCase() : "";
  return correo.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo) ? correo : null;
}

function hoyCostaRica(): string {
  return new Date(Date.now() - 6 * hora).toISOString().slice(0, 10);
}

function edadEnFecha(fecha: string, hoy: string): number {
  return Number(hoy.slice(0, 4)) - Number(fecha.slice(0, 4))
    - Number(hoy.slice(5) < fecha.slice(5));
}

function validarNacimiento(valor: unknown): { fecha: Timestamp; edad: number } {
  const hoy = hoyCostaRica();
  if (typeof valor !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(valor)
      || valor < "1900-01-01" || valor > hoy) {
    throw new HttpsError("invalid-argument", "La fecha de nacimiento no es válida.");
  }
  const fecha = new Date(`${valor}T12:00:00Z`);
  if (!Number.isFinite(fecha.getTime()) || fecha.toISOString().slice(0, 10) !== valor) {
    throw new HttpsError("invalid-argument", "La fecha de nacimiento no es válida.");
  }
  const edad = edadEnFecha(valor, hoy);
  if (edad < 13) {
    throw new HttpsError("failed-precondition", "Debes tener al menos 13 años.", "edad-minima");
  }
  return { fecha: Timestamp.fromDate(fecha), edad };
}

export const registrarEdad = onCall(async ({ auth, data }) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const { fecha, edad } = validarNacimiento(data?.fecha);
  const db = getFirestore();
  const usuario = db.collection("usuarios").doc(auth.uid);
  await db.runTransaction(async (tx) => {
    const perfil = await tx.get(usuario);
    const inicial = perfil.get("estadoRegistro") === "edad";
    const anteriorSinEdad = perfil.get("estadoRegistro") == null && perfil.get("activo") === true
      && perfil.get("idRol") === "usuario" && perfil.get("fechaNacimiento") == null;
    if (!inicial && !anteriorSinEdad) {
      const registrada = perfil.get("fechaNacimiento");
      if (registrada instanceof Timestamp && registrada.isEqual(fecha)) return;
      throw new HttpsError("failed-precondition", "La fecha ya fue registrada.");
    }
    tx.update(usuario, {
      fechaNacimiento: fecha,
      activo: edad >= 18,
      estadoRegistro: edad >= 18 ? "adulto" : "responsable",
      fechaActualizacion: FieldValue.serverTimestamp(),
    });
  });
});

export const actualizarNacimiento = onCall(async ({ auth, data }) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const { fecha, edad } = validarNacimiento(data?.fecha);
  const db = getFirestore();
  const usuario = db.collection("usuarios").doc(auth.uid);
  await db.runTransaction(async (tx) => {
    const perfil = await tx.get(usuario);
    if (perfil.get("activo") !== true) {
      throw new HttpsError("permission-denied", "La cuenta aún no está activa.");
    }
    const anterior = perfil.get("fechaNacimiento");
    const eraMenor = anterior instanceof Timestamp && edadEnFecha(
      anterior.toDate().toISOString().slice(0, 10), hoyCostaRica(),
    ) < 18;
    if ((edad < 18 && !eraMenor) || (edad >= 18 && eraMenor)) {
      throw new HttpsError("failed-precondition", "Solicita la corrección de la fecha a admin@cristovienecr.com.", "revision-fecha");
    }
    tx.update(usuario, { fechaNacimiento: fecha, fechaActualizacion: FieldValue.serverTimestamp() });
  });
});

export const enviarAutorizacionParental = onCall({ secrets: [resendApiKey] }, async ({ auth, data }) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const correo = correoValido(data?.correo);
  if (!correo || correo === correoValido(auth.token.email)) {
    throw new HttpsError("invalid-argument", "Indica un correo distinto al de tu cuenta.", "correo-responsable");
  }
  const db = getFirestore();
  const usuario = db.collection("usuarios").doc(auth.uid);
  const solicitud = db.collection(autorizaciones).doc(auth.uid);
  const limite = db.collection("limitesAutorizacionParental").doc(hash(correo));
  const token = randomBytes(32).toString("hex");
  const idSolicitud = randomBytes(16).toString("hex");
  const ahora = Date.now();
  const url = new URL("/autorizar-registro", origen.value() || `https://${process.env.GCLOUD_PROJECT}.web.app`);
  if (url.protocol !== "https:") throw new HttpsError("internal", "El enlace de autorización no está configurado.");
  url.hash = token;

  await db.runTransaction(async (tx) => {
    const [perfil, anterior, destino] = await Promise.all([tx.get(usuario), tx.get(solicitud), tx.get(limite)]);
    if (!["responsable", "correo", "rechazado"].includes(perfil.get("estadoRegistro"))) {
      throw new HttpsError("failed-precondition", "La cuenta no está esperando una autorización por correo.");
    }
    const envioAnterior = anterior.get("enviadoEn");
    const ventana = destino.get("inicioEn");
    const vigente = ventana instanceof Timestamp && ventana.toMillis() > ahora - hora;
    const intentos = vigente ? Number(destino.get("intentos")) : 0;
    if ((envioAnterior instanceof Timestamp && envioAnterior.toMillis() > ahora - 60000) || intentos >= 5) {
      throw new HttpsError("resource-exhausted", "Espera antes de enviar otra solicitud.");
    }
    tx.set(limite, {
      inicioEn: vigente ? ventana : Timestamp.fromMillis(ahora),
      intentos: intentos + 1,
      expiraEn: Timestamp.fromMillis(ahora + 24 * hora),
    });
    tx.set(solicitud, {
      estado: "correo",
      idSolicitud,
      correoResponsable: correo,
      correoAdolescente: perfil.get("correoElectronico"),
      tokenHash: hash(token),
      enlaceExpiraEn: Timestamp.fromMillis(ahora + horasEnlace * hora),
      enviadoEn: Timestamp.fromMillis(ahora),
      expiraEn: Timestamp.fromMillis(ahora + 30 * 24 * hora),
    });
    tx.update(usuario, { estadoRegistro: "correo", fechaActualizacion: FieldValue.serverTimestamp() });
  });

  const respuesta = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: `Bearer ${resendApiKey.value()}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      from: resendFromEmail.value(),
      to: [correo],
      subject: "Autorización de registro · Cristo Viene App",
      ...plantillaCorreo("autorizacion-parental", {
        correo, url_autorizacion: url.href, horas_expiracion: horasEnlace,
      }),
      text: `Si eres la madre, el padre o la persona representante legal, revisa la solicitud de registro y responde en este enlace. Vence en ${horasEnlace} horas.\n\n${url.href}\n\nSi das tu autorización, la iglesia deberá verificarla y aprobar el registro antes de activar la cuenta. Si rechazas la solicitud, la cuenta seguirá inactiva.\n\nSi no reconoces esta solicitud, puedes ignorarla o escribir a admin@cristovienecr.com.`,
    }),
  });
  if (!respuesta.ok) throw new HttpsError("unavailable", "No se pudo enviar el correo. Intenta más tarde.");
});

const aviso = `La Asociación Cristiana Cristo Viene de Cartago (Avenida 2, Calle 6, 200 metros al oeste de la esquina suroeste de Plaza Mayor, Cartago, Costa Rica) usará los datos de la cuenta y del perfil del adolescente para gestionar su acceso a Cristo Viene App. El personal autorizado usará tu nombre, correo y vínculo declarado para verificar y dejar constancia de esta autorización. La cuenta permite participar en actividades de la comunidad. Las publicaciones y comentarios pueden ser visibles para otras personas y mostrar nombre y foto según la función. El correo de la cuenta, tu nombre, tu vínculo y esta decisión se usan para gestionar la solicitud. Tu autorización es voluntaria y la cuenta seguirá inactiva si la rechazas. Puedes solicitar acceso, rectificación o supresión de datos y retirar tu autorización en admin@cristovienecr.com.`;

function pagina(contenido: string): string {
  return `<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Cristo Viene App · Autorización de registro</title><style>body{font:1rem/1.55 system-ui,sans-serif;margin:2rem auto;padding:0 1rem;max-width:42rem}label{display:block;margin:.8rem 0}input,select,button{font:inherit}button{margin:.5rem .5rem .5rem 0}</style><main><h1>Autorización de registro</h1>${contenido}</main></html>`;
}

export const responderAutorizacionParental = onRequest(async (req, res) => {
  const nonce = randomBytes(18).toString("base64");
  res.set({
    "Cache-Control": "no-store",
    "Referrer-Policy": "no-referrer",
    "X-Content-Type-Options": "nosniff",
    "Content-Security-Policy": `default-src 'none'; script-src 'nonce-${nonce}'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'`,
  });
  if (req.method === "GET") {
    res.send(pagina(`<p>${aviso}</p><p><a href="/legal/privacidad" target="_blank" rel="noopener noreferrer">Política de privacidad</a> · <a href="/legal/terminos" target="_blank" rel="noopener noreferrer">Términos y condiciones</a></p>
      <p id="sin-enlace">Abre el enlace del correo para responder.</p>
      <form method="post" id="respuesta" hidden>
        <input type="hidden" name="token" id="token"><input type="hidden" name="version" value="${versionConsentimiento}">
        <label>Correo de la cuenta del adolescente <input name="correoAdolescente" type="email" maxlength="254" required></label>
        <label>Tu nombre completo <input autocomplete="name" name="nombre" maxlength="120" required></label>
        <label>Tu vínculo legal <select name="relacion" required><option value="">Selecciona</option>${relaciones.map((r) => `<option>${r}</option>`).join("")}</select></label>
        <label><input type="checkbox" name="consentimiento" value="si"> Confirmo que tengo facultades para representar al adolescente y autorizo expresamente el registro y el tratamiento de sus datos para las finalidades descritas.</label>
        <button name="decision" value="autorizar">Autorizar registro</button><button name="decision" value="rechazar">Rechazar registro</button>
      </form><script nonce="${nonce}">
        const token = location.hash.slice(1);
        if (/^[a-f0-9]{64}$/.test(token)) {
          document.getElementById('token').value = token;
          document.getElementById('sin-enlace').hidden = true;
          document.getElementById('respuesta').hidden = false;
        }
      </script>`));
    return;
  }
  if (req.method !== "POST") {
    res.set("Allow", "GET, POST").status(405).end();
    return;
  }
  const { token, version, nombre, relacion, decision, consentimiento } = req.body ?? {};
  const correo = correoValido(req.body?.correoAdolescente);
  const autoriza = decision === "autorizar";
  if (typeof token !== "string" || !/^[a-f0-9]{64}$/.test(token) || version !== versionConsentimiento
      || !correo || typeof nombre !== "string" || nombre.trim().length < 2 || nombre.length > 120
      || !relaciones.includes(relacion) || (autoriza ? consentimiento !== "si" : decision !== "rechazar")) {
    res.status(400).send(pagina("<p>Revisa los datos y marca la casilla si deseas autorizar. Puedes volver al enlace del correo.</p>"));
    return;
  }

  const db = getFirestore();
  const aceptada = await db.runTransaction(async (tx) => {
    const resultado = await tx.get(db.collection(autorizaciones).where("tokenHash", "==", hash(token)).limit(1));
    const solicitud = resultado.docs[0];
    if (!solicitud || solicitud.get("estado") !== "correo" || solicitud.get("correoAdolescente") !== correo
        || solicitud.get("enlaceExpiraEn").toMillis() <= Date.now()) return false;
    const usuario = db.collection("usuarios").doc(solicitud.id);
    if ((await tx.get(usuario)).get("estadoRegistro") !== "correo") return false;
    const estado = autoriza ? "revision" : "rechazado";
    tx.update(solicitud.ref, {
      estado,
      nombreResponsable: nombre.trim(),
      relacion,
      versionConsentimiento,
      ...(autoriza ? { aviso, expiraEn: FieldValue.delete() } : {}),
      respondidoEn: FieldValue.serverTimestamp(),
      tokenHash: FieldValue.delete(),
      enlaceExpiraEn: FieldValue.delete(),
    });
    tx.update(usuario, { estadoRegistro: estado, fechaActualizacion: FieldValue.serverTimestamp() });
    return true;
  });
  if (!aceptada) {
    res.status(400).send(pagina("<p>La solicitud ya fue usada, venció o el correo de la cuenta no coincide. Revisa el correo de la cuenta o pide un enlace nuevo desde la app.</p>"));
    return;
  }
  res.send(pagina(autoriza
    ? "<p>Tu autorización quedó registrada. La Asociación verificará tu vínculo con el adolescente antes de activar su cuenta.</p>"
    : "<p>Tu decisión quedó registrada. La cuenta seguirá inactiva.</p>"));
});

export const listarAutorizacionesParentales = onCall(async ({ auth }) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const db = getFirestore();
  const perfil = await db.collection("usuarios").doc(auth.uid).get();
  if (perfil.get("idRol") !== "admin" || perfil.get("activo") !== true) {
    throw new HttpsError("permission-denied", "Se requiere una cuenta administradora.");
  }
  const pendientes = await db.collection(autorizaciones).where("estado", "==", "revision").limit(50).get();
  return pendientes.docs.map((doc) => ({
    id: doc.id,
    idSolicitud: doc.get("idSolicitud"),
    correoAdolescente: doc.get("correoAdolescente"),
    nombreResponsable: doc.get("nombreResponsable"),
    correoResponsable: doc.get("correoResponsable"),
    relacion: doc.get("relacion"),
  }));
});

export const revisarAutorizacionParental = onCall(async ({ auth, data }) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const { id, idSolicitud, aprobar, metodo } = data ?? {};
  if (typeof id !== "string" || !id || id.includes("/") || typeof aprobar !== "boolean"
      || typeof idSolicitud !== "string" || !/^[a-f0-9]{32}$/.test(idSolicitud)
      || (aprobar && !verificaciones.includes(metodo))) {
    throw new HttpsError("invalid-argument", "Indica la decisión y cómo verificaste al responsable.");
  }
  const db = getFirestore();
  const usuarios = db.collection("usuarios");
  const usuario = usuarios.doc(id);
  const solicitud = db.collection(autorizaciones).doc(id);
  await db.runTransaction(async (tx) => {
    const [admin, perfil, pendiente] = await Promise.all([
      tx.get(usuarios.doc(auth.uid)), tx.get(usuario), tx.get(solicitud),
    ]);
    if (admin.get("idRol") !== "admin" || admin.get("activo") !== true) {
      throw new HttpsError("permission-denied", "Se requiere una cuenta administradora.");
    }
    const estado = aprobar ? "aprobado" : "rechazado";
    if (pendiente.get("idSolicitud") !== idSolicitud) {
      throw new HttpsError("failed-precondition", "La solicitud cambió. Actualiza la lista.");
    }
    if (perfil.get("estadoRegistro") === estado && pendiente.get("estado") === estado) return;
    if (perfil.get("estadoRegistro") !== "revision" || pendiente.get("estado") !== "revision") {
      throw new HttpsError("failed-precondition", "La solicitud ya no está pendiente de revisión.");
    }
    tx.update(solicitud, {
      estado,
      ...(aprobar ? { metodo } : {}),
      revisadoPor: auth.uid,
      revisadoEn: FieldValue.serverTimestamp(),
    });
    tx.update(usuario, { activo: aprobar, estadoRegistro: estado, fechaActualizacion: FieldValue.serverTimestamp() });
  });
});
