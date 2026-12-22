import {randomUUID} from "node:crypto";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getStorage} from "firebase-admin/storage";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import {onDocumentUpdated} from "firebase-functions/v2/firestore";
import catalogo from "./membresia.json";
import {conservarAnterior, prefijos} from "./indiceMiembros";

function exigir(ok: unknown): asserts ok {
  if (!ok) throw new HttpsError("invalid-argument", "Revisa las respuestas.");
}

function validarDireccion(valor: any) {
  const {provincia, canton, distrito} = valor ?? {};
  const zonas: Record<string, Record<string, string[]>> = catalogo.ubicaciones;
  exigir(typeof provincia === "string" && typeof canton === "string" &&
    typeof distrito === "string" && Object.hasOwn(zonas, provincia) &&
    Object.hasOwn(zonas[provincia], canton) && zonas[provincia][canton].includes(distrito));
  return {provincia, canton, distrito};
}

function seleccion(valores: unknown, opciones: string[], aplica: boolean) {
  if (!aplica) return [];
  exigir(Array.isArray(valores) && valores.length > 0 && valores.length <= opciones.length &&
    valores.every(v => opciones.includes(v)));
  return [...new Set(valores)];
}

function validarSolicitud(datos: any) {
  const {civil, telefono, asiste, bautizado, recibe, da, sirve} = datos;
  exigir(catalogo.civil.includes(civil) && typeof telefono === "string" && /^\d{8}$/.test(telefono));
  exigir(typeof asiste === "string" && /^(0[1-9]|1[0-2])\/\d{2}$/.test(asiste));
  exigir([bautizado, recibe, da, sirve].every(v => typeof v === "boolean"));
  return {
    estadoCivil: civil, telefono, direccion: validarDireccion(datos.direccion),
    asisteDesde: asiste, bautizado, recibeDiscipulado: recibe, daDiscipulado: da,
    grupos: seleccion(datos.grupos, catalogo.grupos, recibe),
    sirve, ministerios: seleccion(datos.ministerios, catalogo.ministerios, sirve),
  };
}

export const solicitarMembresia = onCall(async ({auth, data}) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const uid = auth.uid;
  const db = getFirestore();
  const {idEvento, foto} = data ?? {};
  exigir(typeof idEvento === "string" && /^[^/]{1,150}$/.test(idEvento));
  const campos = validarSolicitud(data);
  exigir(typeof foto === "string" && foto.length <= 682668);
  const bytes = Buffer.from(foto, "base64");
  exigir(bytes.length >= 45 && bytes.length <= 512000 &&
    bytes.subarray(0, 8).toString("hex") === "89504e470d0a1a0a" &&
    bytes.subarray(-8).toString("hex") === "49454e44ae426082");
  const evento = db.collection("eventos").doc(idEvento);
  const asistencia = evento.collection("asistentes").doc(uid);
  const perfil = db.collection("usuarios").doc(uid);
  const miembro = db.collection("miembros").doc(uid);
  function comprobar(e: FirebaseFirestore.DocumentSnapshot, p: FirebaseFirestore.DocumentSnapshot) {
    if (p.get("activo") !== true) throw new HttpsError("permission-denied", "Perfil inactivo.");
    if (e.get("activo") !== true || e.get("membresia") !== true) {
      throw new HttpsError("failed-precondition", "Evento no disponible.");
    }
  }
  const [e,p,inscrito] = await db.getAll(evento, perfil, asistencia);
  comprobar(e,p);
  if (inscrito.get("estado") === "confirmado") {
    const previo = await miembro.get();
    if (previo.exists) return {confirmado:true, telefono:previo.get("telefono")};
  }
  const carpeta = "miembros/" + uid + "/";
  const formulario = miembro.collection("formulariosMiembro").doc(randomUUID());
  const archivo = getStorage().bucket().file(carpeta + formulario.id + ".png");
  await archivo.save(bytes, {resumable: false, contentType: "image/png"});
  const ahora = FieldValue.serverTimestamp();
  let anterior: unknown;
  try {
    anterior = await db.runTransaction(async tx => {
      const [ev, usuario, registro, previo] = await tx.getAll(evento, perfil, asistencia, miembro);
      comprobar(ev, usuario);
      if (registro.get("estado") === "confirmado" && previo.exists) return archivo.name;
      conservarAnterior(tx, previo, previo.get("tituloEvento") ?? previo.get("idEvento") ?? "");
      const ficha = {
        ...campos, idUsuario: uid, idEvento, fotoRuta: archivo.name,
        tituloEvento: ev.get("titulo") ?? idEvento,
        nombre: usuario.get("nombre") ?? "", primerApellido: usuario.get("primerApellido") ?? "",
        segundoApellido: usuario.get("segundoApellido") ?? "",
        correoElectronico: usuario.get("correoElectronico") ?? "",
        fechaCreacion: ahora, fechaActualizacion: ahora,
      };
      const solicitud = {...ficha, prefijos:prefijos(ficha)};
      tx.create(formulario, solicitud);
      tx.set(miembro, {
        ...solicitud, conHistorial:true, fechaCreacion: previo.get("fechaCreacion") ?? ahora,
      }, {merge: true});
      tx.update(perfil, {telefono: campos.telefono, direccion: campos.direccion, fechaActualizacion: ahora});
      if (registro.get("estado") !== "confirmado") {
        tx.set(asistencia, {estado: "confirmado", fechaCreacion: registro.get("fechaCreacion") ?? ahora}, {merge:true});
        tx.update(evento, {contadorAsistentes: FieldValue.increment(1)});
      }
      return null;
    });
  } catch (error) {
    // Una respuesta perdida no implica que la transacción haya fallado.
    if (!(await formulario.get()).exists) await archivo.delete({ignoreNotFound:true}).catch(() => {});
    throw error;
  }
  if (typeof anterior === "string" && anterior.startsWith(carpeta)) {
    await archivo.bucket.file(anterior).delete({ignoreNotFound:true}).catch(() => {});
  }
  return {confirmado: true, telefono: anterior === archivo.name
    ? (await miembro.get()).get("telefono") : campos.telefono};
});

export const guardarDireccionPersonal = onCall(async ({auth, data}) => {
  if (!auth) throw new HttpsError("unauthenticated", "Inicia sesión.");
  const direccion = validarDireccion(data?.direccion);
  const db = getFirestore(), uid = auth.uid;
  const perfil = db.collection("usuarios").doc(uid);
  const miembro = db.collection("miembros").doc(uid);
  const id = data.idFamilia;
  exigir(id == null || (typeof id === "string" && /^[^/]{1,150}$/.test(id)));
  await db.runTransaction(async tx => {
    const [p,m] = await tx.getAll(perfil, miembro);
    if (p.get("activo") !== true) throw new HttpsError("permission-denied", "Perfil inactivo.");
    const cambios = {direccion, fechaActualizacion: FieldValue.serverTimestamp()};
    if (id) {
      const indice = await tx.get(perfil.collection("familias").doc(id));
      if (indice.get("estado") === "activo" && indice.get("rol") === "admin") {
        tx.update(db.collection("familias").doc(id), cambios);
      }
    }
    tx.update(perfil, cambios);
    if (m.exists && Object.entries(direccion).some(([k,v]) => m.get("direccion")?.[k] !== v)) {
      tx.update(miembro, cambios);
    }
  });
  return {ok:true};
});

// Relee el perfil actual para tolerar reintentos y entregas fuera de orden.
export const sincronizarContactoMiembro = onDocumentUpdated(
  {document:"usuarios/{uid}", retry:true}, async event => {
    const antes = event.data?.before, despues = event.data?.after;
    const claves = ["telefono","nombre","primerApellido","segundoApellido","correoElectronico"];
    if (!antes || !despues || claves.every(k=>antes.get(k) === despues.get(k))) return;
    const db = getFirestore();
    const miembro = db.collection("miembros").doc(event.params.uid);
    await db.runTransaction(async tx => {
      const m = await tx.get(miembro);
      if (!m.exists) return;
      const p = await tx.get(despues.ref);
      if (p.exists && claves.some(k=>(m.get(k)??"") !== (p.get(k)??""))) {
        const contacto=Object.fromEntries(claves.map(k=>[k,p.get(k)??""]));
        tx.update(miembro, {...contacto,prefijos:prefijos(contacto), fechaActualizacion:FieldValue.serverTimestamp()});
      }
    });
  });
