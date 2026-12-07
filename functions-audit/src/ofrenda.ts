import {HttpsError, onCall} from "firebase-functions/v2/https";
import {FieldValue, getFirestore} from "firebase-admin/firestore";

export const prepararSinpe = onCall(async ({auth, data}) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const {idBanco, idIniciativa, operacion, monto} = data ?? {};
  const validId = (value: unknown) => typeof value === "string" && value.length > 0 && value.length <= 200 && !value.includes("/");
  if (!validId(idBanco) || !validId(idIniciativa) || typeof operacion !== "string" ||
      !/^[a-zA-Z0-9]{20}$/.test(operacion) || !Number.isSafeInteger(monto) || monto <= 0) {
    throw new HttpsError("invalid-argument", "Revisa el monto y la selección.");
  }
  const db = getFirestore();
  const iniciativa = db.collection("iniciativas").doc(idIniciativa);
  const banco = db.collection("bancosSinpe").doc(idBanco);
  const ofrenda = db.collection("ofrendas").doc(auth.uid + "_" + operacion);
  return db.runTransaction(async tx => {
    const [i, b, anterior, perfil] = await tx.getAll(iniciativa, banco, ofrenda, db.collection("usuarios").doc(auth.uid));
    if (perfil.get("activo") !== true) throw new HttpsError("permission-denied", "Perfil inactivo.");
    const numero = String(b.get("numeroSinpe") ?? "").replace(/[ -]/g, "");
    if (i.get("activo") !== true || b.get("activo") !== true || !/^\d{8}$/.test(numero)) {
      throw new HttpsError("failed-precondition", "El banco o la iniciativa no están disponibles.");
    }
    if (anterior.exists) {
      if (anterior.get("monto") !== monto || anterior.get("idBanco") !== idBanco || anterior.get("idIniciativa") !== idIniciativa) {
        throw new HttpsError("already-exists", "La operación ya fue registrada.");
      }
    } else {
      tx.create(ofrenda, {idUsuario: auth.uid, idIniciativa, idBanco, monto, estado: "pendiente", moneda: "CRC", fecha: FieldValue.serverTimestamp()});

    }
    return {sms: ["PASE", monto, numero, "OFRENDA"].join(" ")};
  });
});

export const confirmarOfrenda = onCall(async ({auth, data}) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  if (typeof data?.id !== "string" || !data.id || data.id.includes("/")) {
    throw new HttpsError("invalid-argument", "Identificador inválido.");
  }
  const db = getFirestore();
  const ofrenda = db.collection("ofrendas").doc(data.id);
  await db.runTransaction(async tx => {
    const [perfil, registro] = await tx.getAll(db.collection("usuarios").doc(auth.uid), ofrenda);
    if (!perfil.data()?.activo || perfil.get("idRol") !== "admin") {
      throw new HttpsError("permission-denied", "Requiere administración.");
    }
    if (registro.data()?.estado === "confirmada") return;
    if (registro.data()?.estado !== "pendiente") throw new HttpsError("failed-precondition", "La ofrenda no está pendiente.");
    tx.update(ofrenda, {estado: "confirmada", idUsuarioActualizacion: auth.uid, fechaConfirmacion: FieldValue.serverTimestamp()});
    tx.update(db.collection("iniciativas").doc(registro.get("idIniciativa")), {montoRecaudado: FieldValue.increment(registro.get("monto"))});
  });
});
