import {Firestore, getFirestore, Timestamp} from "firebase-admin/firestore";
import {onSchedule} from "firebase-functions/v2/scheduler";

const vigencia = 14 * 24 * 60 * 60 * 1000;

function aniversario(archivo: Date) {
  const fecha = new Date(archivo);
  fecha.setUTCFullYear(fecha.getUTCFullYear() + 1);
  if (fecha.getUTCMonth() !== archivo.getUTCMonth()) fecha.setUTCDate(0);
  return fecha;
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
        archivadaEn: archivo,
        eliminarEn: aniversario(archivo),
      }, {lastUpdateTime: doc.updateTime});
    }
    await lote.commit();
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
