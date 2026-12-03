import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {onDocumentWritten} from "firebase-functions/v2/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

// Reconciliar el estado actual permite procesar reintentos y entregas fuera de orden.
function observar(coleccion: string, hijos: string, contador: string) {
  return onDocumentWritten({document: coleccion + "/{id}/" + hijos + "/{item}", retry: true}, async event => {
    const db = getFirestore();
    const padre = db.collection(coleccion).doc(event.params.id);
    const hijo = padre.collection(hijos).doc(event.params.item);
    const marca = padre.collection("_conteo_" + hijos).doc(hijo.id);
    await db.runTransaction(async tx => {
      const [actual, contado, entidad] = await tx.getAll(hijo, marca, padre);
      if (actual.exists === contado.exists || !entidad.exists) return;
      if (actual.exists && hijos === "oraciones") {
        const autor = entidad.get("idAutor") ??
          (await tx.get(db.collection("autoriasPeticiones").doc(padre.id))).data()?.uid;
        if (autor && autor !== hijo.id) {
          const usuario = db.collection("usuarios").doc(autor);
          const aviso = usuario.collection("notificaciones").doc("oracion_" + padre.id);
          const [perfil, preferencias, previo] = await tx.getAll(usuario, usuario.collection("preferencias").doc("config"), aviso);
          if (perfil.data()?.activo && preferencias.data()?.notificaciones?.generales !== false) {
            const ahora = FieldValue.serverTimestamp();
            tx.set(aviso, {
              tipo: "oracion", origen: "peticionOracion", idEntidad: padre.id,
              grupo: "oracion_" + padre.id, titulo: "Han orado por tu petición",
              subtitulo: entidad.get("titulo") || "", leida: false,
              fechaCreacion: previo.data()?.fechaCreacion ?? ahora, fechaActualizacion: ahora,
            }, {merge: true});
            if (!previo.exists || previo.get("leida") === true) {
              tx.set(usuario.collection("resumen").doc("notificaciones"), {noLeidas: FieldValue.increment(1)}, {merge:true});
            }
          }
        }
      }
      if (actual.exists) tx.create(marca, {contado: true});
      else tx.delete(marca);
      tx.update(padre, {[contador]: Math.max(0, Number(entidad.data()?.[contador] ?? 0) + (actual.exists ? 1 : -1))});
    });
  });
}
export const contarLikesBoletin = observar("boletin", "likes", "contadorLikes");
export const contarComentariosBoletin = observar("boletin", "comentarios", "contadorComentarios");
export const contarOraciones = observar("peticionesOracion", "oraciones", "contadorOraciones");
export const contarComentariosPeticion = observar("peticionesOracion", "comentarios", "contadorComentarios");

export const leerNotificacion = onCall(async request => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const id = request.data?.id;
  if (typeof id !== "string" || !id || id.includes("/")) throw new HttpsError("invalid-argument", "Identificador inválido.");
  const db = getFirestore();
  const usuario = db.collection("usuarios").doc(uid);
  const aviso = usuario.collection("notificaciones").doc(id);
  const resumen = usuario.collection("resumen").doc("notificaciones");
  await db.runTransaction(async tx => {
    const [perfil, item, total] = await tx.getAll(usuario, aviso, resumen);
    if (!perfil.data()?.activo) throw new HttpsError("permission-denied", "Cuenta inactiva.");
    if (!item.exists || item.get("leida") === true) return;
    tx.update(aviso, {leida:true});
    tx.set(resumen, {noLeidas:Math.max(0, Number(total.data()?.noLeidas ?? 0) - 1)}, {merge:true});
  });
});
