const {test} = require("node:test");
const assert = require("node:assert/strict");
const {getFirestore} = require("firebase-admin/firestore");
assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):\d+$/);
process.env.GCLOUD_PROJECT = "demo-cristo-viene";
const funciones = require("../lib/index");

test("Una oración mantiene un único aviso y los reintentos conservan los contadores", async () => {
  const db = getFirestore();
  const autor = db.doc("usuarios/autor-contenido");
  const peticion = db.doc("peticionesOracion/prueba-contenido");
  const aviso = autor.collection("notificaciones").doc("oracion_" + peticion.id);
  const actor = "lector-contenido";
  const hijo = peticion.collection("oraciones").doc(actor);
  const evento = {params:{id:peticion.id,item:actor}};
  await autor.set({activo:true});
  await peticion.set({esAnonima:true,idAutor:null,titulo:"Prueba",contadorOraciones:0});
  await db.doc("autoriasPeticiones/" + peticion.id).set({uid:autor.id});
  await hijo.set({});
  await funciones.contarOraciones.run(evento);
  await funciones.contarOraciones.run(evento);
  assert.equal((await peticion.collection("estadisticas").doc("totales").get()).get("contadorOraciones"),1);
  assert.equal((await aviso.get()).get("leida"),false);
  const lectura = {auth:{uid:autor.id}, data:{id:"oracion_" + peticion.id}};
  await funciones.leerNotificacion.run(lectura);
  await funciones.leerNotificacion.run(lectura);
  assert.equal((await aviso.get()).get("leida"),true);
  await hijo.delete();
  await funciones.contarOraciones.run(evento);
  assert.equal((await peticion.collection("estadisticas").doc("totales").get()).get("contadorOraciones"),0);
  await autor.collection("preferencias").doc("config").set({notificaciones:{generales:false}});
  await hijo.set({});
  await funciones.contarOraciones.run(evento);
  assert.equal((await aviso.get()).get("leida"),true);
});
test("Likes y comentarios conservan el total tras crear, reintentar y borrar", async () => {
  const db = getFirestore();
  for (const [tabla, hijos, campo, handler] of [
    ["boletin","likes","contadorLikes",funciones.contarLikesBoletin],
    ["boletin","comentarios","contadorComentarios",funciones.contarComentariosBoletin],
    ["peticionesOracion","comentarios","contadorComentarios",funciones.contarComentariosPeticion],
  ]) {
    const padre = db.collection(tabla).doc();
    await padre.set({[campo]:0});
    const hijo = padre.collection(hijos).doc();
    const evento = {params:{id:padre.id,item:hijo.id}};
    await hijo.set({});
    await handler.run(evento);
    await handler.run(evento);
    assert.equal((await padre.collection("estadisticas").doc("totales").get()).get(campo),1);
    await hijo.delete();
    await handler.run(evento);
    assert.equal((await padre.collection("estadisticas").doc("totales").get()).get(campo),0);
  }
});

test("Quitar una reacción anterior conserva la base histórica", async () => {
  const padre = getFirestore().collection("boletin").doc();
  await padre.set({contadorLikes:10});
  await padre.collection("_conteo_likes").doc("anterior").set({contado:true});
  await funciones.contarLikesBoletin.run({params:{id:padre.id,item:"anterior"}});
  const delta = await padre.collection("estadisticas").doc("totales").get();
  assert.equal((await padre.get()).get("contadorLikes")+delta.get("contadorLikes"),9);
});
