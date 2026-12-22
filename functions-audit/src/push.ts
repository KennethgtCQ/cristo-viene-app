import { createHash } from "node:crypto";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onDocumentWritten } from "firebase-functions/v2/firestore";

const dias90 = 90 * 86400000;
const id = (token: string) => createHash("sha256").update(token).digest("hex");

export const dispositivoPush = onCall({region:"us-central1", maxInstances:3}, async req => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const {token, baja, anterior} = req.data ?? {};
  if (typeof token !== "string" || token.length < 32 || token.length > 4096 ||
      typeof baja !== "boolean") throw new HttpsError("invalid-argument", "Datos inválidos.");
  const db = getFirestore();
  const devices = db.collection("dispositivosPush");
  const ref = devices.doc(id(token));
  await db.runTransaction(async tx => {
    if (baja) {
      if ((await tx.get(ref)).get("uid") === uid) tx.delete(ref);
      return;
    }
    if ((await tx.get(db.doc("usuarios/"+uid))).get("activo") !== true)
      throw new HttpsError("permission-denied", "Perfil inactivo.");
    const own = await tx.get(devices.where("uid","==",uid).limit(6));
    const others = own.docs.filter(d => d.id !== ref.id &&
      d.id !== (typeof anterior === "string" ? id(anterior) : "") &&
      d.get("fecha").toMillis() > Date.now()-dias90)
      .sort((a,b)=>b.get("fecha").toMillis()-a.get("fecha").toMillis()).slice(0,4);
    for (const d of own.docs) {
      if (d.id !== ref.id && !others.includes(d)) tx.delete(d.ref);
    }
    tx.set(ref,{uid,token,fecha:FieldValue.serverTimestamp()});
  });
  return {ok:true};
});

export function permitido(tipo:string, prefs:Record<string,boolean> = {}) {
  switch(tipo) {
    case "evento": case "ministerio": case "ministerios":
      return prefs.eventosYActividades !== false;
    case "boletin": case "boletinAprobado": case "boletinRechazado":
    case "noticia": case "publicacion": case "versiculo":
      return prefs.noticiasYContenido !== false;
    case "anuncio": case "recordatorio": case "oracion": case "peticion":
      return prefs.generales !== false;
    default: return false;
  }
}

export function nuevoAviso(antes?: FirebaseFirestore.DocumentData, despues?: FirebaseFirestore.DocumentData) {
  return despues?.leida === false && (!antes || antes.leida === true);
}

export const enviarAvisoPush = onDocumentWritten({
  document:"usuarios/{uid}/notificaciones/{aviso}", region:"us-central1", maxInstances:3,
}, async event => {
  const after = event.data?.after;
  if (!after || !nuevoAviso(event.data?.before.data(),after.data())) return;
  const {uid} = event.params;
  const db = getFirestore();
  const usuario = db.doc("usuarios/"+uid);
  const devices = await db.collection("dispositivosPush").where("uid","==",uid).limit(5).get();
  const activos = devices.docs.filter(d=>d.get("fecha").toMillis()>Date.now()-dias90);
  if (!activos.length) return;
  // Reservar una sola entrega aunque Eventarc repita el evento.
  const enviar = await db.runTransaction(async tx => {
    const [perfil,prefs,actual] = await tx.getAll(usuario,usuario.collection("preferencias").doc("config"),after.ref);
    if (!perfil.get("activo") || actual.get("leida") !== false ||
        !after.updateTime?.isEqual(actual.updateTime!) ||
        !permitido(after.get("tipo"),prefs.get("notificaciones") ?? {})) return false;
    tx.update(after.ref,{pushReservado:event.id});
    return true;
  });
  if (!enviar) return;
  // El contenido personal queda dentro de la sesión autenticada.
  const result = await getMessaging().sendEachForMulticast({
    tokens:activos.map(d=>d.get("token")),
    notification:{title:"Cristo Viene",body:"Tienes una nueva notificación."},
    data:{destino:"notificaciones",uid},
    android:{ttl:3600000},
    apns:{headers:{"apns-expiration":String(Math.floor(Date.now()/1000)+3600)},payload:{aps:{sound:"default"}}}
  });
  for (const [i,res] of result.responses.entries()) {
    if (!res.error) continue;
    if (["messaging/registration-token-not-registered","messaging/invalid-registration-token"].includes(res.error.code)) {
      await activos[i].ref.delete({lastUpdateTime:activos[i].updateTime});
    } else console.warn("Error de entrega FCM",res.error.code);
  }
});
