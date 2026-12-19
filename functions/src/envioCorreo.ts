import {createHash} from "node:crypto";
import {setTimeout as esperar} from "node:timers/promises";
import {getAuth} from "firebase-admin/auth";
import {resendApiKey, resendFromEmail} from "./configCorreo";
import {plantillaCorreo, Plantillas} from "./plantillasCorreo";

export const opciones = {secrets: [resendApiKey], maxInstances: 2, concurrency: 2};
export const zona = "America/Costa_Rica";
export const formatoFecha = new Intl.DateTimeFormat("es-CR", {dateStyle: "long", timeZone: zona});
export const texto = (v: unknown) => typeof v === "string" ? v.trim() : "";
const clave = (id: string) => createHash("sha256").update(id).digest("hex");

// Descartar avisos atrasados para evitar enviar información obsoleta.
export function reciente(fecha: string) {
  return Date.now() - Date.parse(fecha) < 60 * 60 * 1000;
}

export async function enviar(uid: string, id: string, asunto: string,
  crear: (correo: string) => ReturnType<typeof plantillaCorreo> & {text: string}) {
  const usuario = await getAuth().getUser(uid).catch(error => {
    if (error.code !== "auth/user-not-found") throw error;
    return null;
  });
  if (!usuario?.email || usuario.disabled || !usuario.emailVerified) return false;
  return enviarDireccion(usuario.email, id, asunto, crear(usuario.email));
}

export async function enviarDireccion(correo: string, id: string, asunto: string,
  mensaje: ReturnType<typeof plantillaCorreo> & {text: string}) {
  const solicitud = {
    method: "POST",
    headers: {
      Authorization: "Bearer " + resendApiKey.value(),
      "Content-Type": "application/json",
      "Idempotency-Key": clave(id),
    },
    body: JSON.stringify({
      from: resendFromEmail.value(), to: [correo],
      subject: asunto + " · Cristo Viene", ...mensaje,
    }),
  };
  for (const pausa of [0, 1000, 3000]) {
    if (pausa) await esperar(pausa);
    const respuesta = await fetch("https://api.resend.com/emails", {
      ...solicitud, signal: AbortSignal.timeout(6000),
    }).catch(() => null);
    if (!respuesta) continue;
    if (respuesta.ok) return true;
    const status = respuesta.status;
    if (![408, 409, 429].includes(status) && status < 500) {
      console.error("Resend rechazó un correo", {asunto, status});
      return false;
    }
  }
  throw new Error("Se agotaron los intentos de envío: " + asunto);
}

export function aviso<T extends keyof Plantillas>(tipo: T, datos: Plantillas[T] & {correo: string}) {
  const mensaje = plantillaCorreo(tipo, datos);
  // Los avisos usan párrafos y un título. Conservar su contenido en la alternativa de texto.
  const text = Array.from(mensaje.html.matchAll(/<(p|h1) [^>]*>(.*?)<\/\1>/gs), m => m[2])
    .join("\n").replace(/<br\s*\/?>/g, "\n").replace(/<[^>]+>/g, "")
    .replaceAll("&lt;", "<").replaceAll("&gt;", ">").replaceAll("&quot;", '"')
    .replaceAll("&#39;", "'").replaceAll("&amp;", "&");
  return {...mensaje, text};
}
