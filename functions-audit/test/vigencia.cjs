const {test} = require("node:test");
const assert = require("node:assert/strict");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {procesarPeticiones} = require("../lib/vigenciaPeticiones");

test("La petición anónima se archiva a los 14 días y se borra un año después", async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST ?? "", /^(localhost|127\.0\.0\.1):\d+$/);
  const app = initializeApp({projectId: "demo-cristo-viene"});
  try {
    const db = getFirestore(app);
    const padre = db.doc("peticionesOracion/vigencia");
    const autoria = db.doc("autoriasPeticiones/vigencia");
    const comentario = padre.collection("comentarios").doc("c");
    const respuesta = padre.collection("comentarios").doc("r");
    const anterior = db.doc("peticionesOracion/archivoAnterior");
    await anterior.set({visibilidad:"archivada", archivadaEn:new Date("2024-01-01")});
    await anterior.collection("comentarios").doc("viejo").set({texto:"Anterior"});
    await respuesta.set({idPadre:"c"});
    const reaccion = padre.collection("oraciones").doc("u");
    const aviso = db.doc("usuarios/u/notificaciones/oracion_vigencia");
    await padre.set({fechaCreacion: new Date("2024-02-15T12:00Z"), visibilidad: "publica", idAutor: null});
    await autoria.set({uid: "u"});
    for (const ref of [comentario, reaccion, aviso]) await ref.set({dato: true});
    await procesarPeticiones(db, new Date("2024-02-29T11:59Z"));
    assert.equal((await padre.get()).get("visibilidad"), "publica");
    assert.ok((await comentario.get()).exists);
    assert.ok((await anterior.collection("comentarios").get()).empty);
    await procesarPeticiones(db, new Date("2024-02-29T12:00Z"));
    assert.equal((await padre.get()).get("visibilidad"), "archivada");
    assert.ok(!(await comentario.get()).exists);
    assert.ok(!(await respuesta.get()).exists);
    assert.ok((await reaccion.get()).exists);
    await procesarPeticiones(db, new Date("2025-02-28T11:59Z"));
    assert.ok((await padre.get()).exists);
    await procesarPeticiones(db, new Date("2025-02-28T12:00Z"));
    for (const ref of [padre, comentario, reaccion, autoria, aviso]) assert.ok(!(await ref.get()).exists);
  } finally {
    await deleteApp(app);
  }
});
