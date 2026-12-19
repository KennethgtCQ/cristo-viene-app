import {FieldPath, FieldValue, Firestore, getFirestore, QueryDocumentSnapshot, Timestamp} from "firebase-admin/firestore";
import {onSchedule} from "firebase-functions/v2/scheduler";

const vigencia = 14 * 24 * 60 * 60 * 1000;

function aniversario(archivo: Date) {
  const fecha = new Date(archivo);
  fecha.setUTCFullYear(fecha.getUTCFullYear() + 1);
  if (fecha.getUTCMonth() !== archivo.getUTCMonth()) fecha.setUTCDate(0);
  return fecha;
}

async function limpiarComentarios(doc: QueryDocumentSnapshot, ahora: Date) {
  const archivo = doc.get("archivadaEn");
  if (doc.get("visibilidad") !== "archivada" || !(archivo instanceof Timestamp)
      || archivo.toMillis() > ahora.getTime()) return;
  const db = doc.ref.firestore;
  for (const nombre of ["comentarios", "_conteo_comentarios"]) {
    const coleccion = doc.ref.collection(nombre);
    while (true) {
      const pagina = await coleccion.limit(400).select().get();
      if (pagina.empty) break;
      const lote = db.batch();
      for (const hijo of pagina.docs) lote.delete(hijo.ref);
      await lote.commit();
      if (pagina.size < 400) break;
    }
  }
  const lote = db.batch();
  lote.set(doc.ref.collection("estadisticas").doc("totales"), {contadorComentarios: 0}, {merge: true});
  lote.update(doc.ref, {contadorComentarios: 0, limpiarComentarios: FieldValue.delete()},
    {lastUpdateTime: doc.updateTime});
  await lote.commit();
}

export async function procesarPeticiones(db: Firestore, ahora: Date) {
  const peticiones = db.collection("peticionesOracion");
  const limite = new Date(ahora.getTime() - vigencia);
  const vencidas = await peticiones.where("visibilidad", "in", ["publica", "privada"])
    .where("fechaCreacion", "<=", limite).orderBy("fechaCreacion", "desc").limit(400).get();
  if (!vencidas.empty) {
    const lote = db.batch();
    for (const doc of vencidas.docs) {
      const creada = doc.get("fechaCreacion");
      if (!(creada instanceof Timestamp)) continue;
      const archivo = new Date(creada.toMillis() + vigencia);
      lote.update(doc.ref, {
        visibilidad: "archivada",
        limpiarComentarios: true,
        archivadaEn: archivo,
        eliminarEn: aniversario(archivo),
      }, {lastUpdateTime: doc.updateTime});
    }
    await lote.commit();
  }

  // La marca queda pendiente si se interrumpe la limpieza después de archivar.
  const pendientes = await peticiones.where("limpiarComentarios", "==", true).limit(400).get();
  for (let i = 0; i < pendientes.size; i += 8) {
    await Promise.all(pendientes.docs.slice(i, i + 8).map(doc => limpiarComentarios(doc, ahora)));
  }

  // Recorrer una sola vez los archivos creados antes de esta política.
  const progreso = db.doc("mantenimiento/comentariosArchivados");
  const estado = await progreso.get();
  if (!estado.get("completo")) {
    const consulta = peticiones.where("visibilidad", "==", "archivada").orderBy(FieldPath.documentId());
    const cursor = estado.get("ultimo");
    const pagina = await (cursor ? consulta.startAfter(cursor) : consulta).limit(40).get();
    const procesadas = new Set(pendientes.docs.map(doc => doc.id));
    for (const doc of pagina.docs) {
      if (!procesadas.has(doc.id) && !doc.get("limpiarComentarios")) await limpiarComentarios(doc, ahora);
    }
    await progreso.set(pagina.size < 40 ? {completo: true} : {ultimo: pagina.docs[39].id});
  }

  const caducadas = await peticiones.where("eliminarEn", "<=", ahora).limit(50).get();
  for (const doc of caducadas.docs) {
    if (doc.get("visibilidad") !== "archivada") continue;
    const archivo = doc.get("archivadaEn");
    if (!(archivo instanceof Timestamp) || aniversario(archivo.toDate()) > ahora) continue;
    const autoria = db.collection("autoriasPeticiones").doc(doc.id);
    const uid = doc.get("idAutor") ?? (await autoria.get()).get("uid");
    // El padre se conserva hasta el último lote para poder reintentar una limpieza interrumpida.
    for (const hijos of await doc.ref.listCollections()) {
      await db.recursiveDelete(hijos);
    }
    const lote = db.batch();
    if (uid) lote.delete(db.collection("usuarios").doc(uid).collection("notificaciones").doc("oracion_" + doc.id));
    lote.delete(autoria);
    lote.delete(doc.ref, {lastUpdateTime: doc.updateTime});
    await lote.commit();
  }
}

export const mantenerPeticiones = onSchedule({
  schedule: "every 60 minutes",
  region: "us-central1",
  timeoutSeconds: 300,
  maxInstances: 1,
}, async () => procesarPeticiones(getFirestore(), new Date()));
