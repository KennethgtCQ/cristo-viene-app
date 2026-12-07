const {test} = require("node:test");
const assert = require("node:assert/strict");
const {getFirestore} = require("firebase-admin/firestore");
assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):\d+$/);
process.env.GCLOUD_PROJECT = "demo-cristo-viene";
const f = require("../lib/index");
const db = getFirestore();

test("Preparar, cancelar y conciliar una ofrenda con reintentos", async () => {
  const iniciativa = db.doc("iniciativas/prueba-sinpe");
  await iniciativa.set({activo:true,montoRecaudado:0});
  await db.doc("bancosSinpe/prueba").set({activo:true,numeroSinpe:"12345678"});
  await db.doc("usuarios/donante").set({activo:true,idRol:"usuario"});
  await db.doc("usuarios/tesorero").set({activo:true,idRol:"admin"});
  const data = {idBanco:"prueba",idIniciativa:iniciativa.id,operacion:"a".repeat(20),monto:1000};
  const solicitud = {auth:{uid:"donante"},data};
  await Promise.all([f.prepararSinpe.run(solicitud),f.prepararSinpe.run(solicitud)]);
  assert.equal((await iniciativa.get()).get("montoRecaudado"),0);
  const confirmacion = {auth:{uid:"tesorero"},data:{id:"donante_"+data.operacion}};
  await assert.rejects(f.confirmarOfrenda.run({...confirmacion,auth:solicitud.auth}));
  await Promise.all([f.confirmarOfrenda.run(confirmacion),f.confirmarOfrenda.run(confirmacion)]);
  assert.equal((await iniciativa.get()).get("montoRecaudado"),1000);
});

test("Repetir un evento de auditoría conserva un único registro", async () => {
  const ref = db.collection("roles").doc();
  await ref.set({nombre:"Prueba",activo:true});
  const event = {id:"evento-"+ref.id,source:"local",time:new Date().toISOString(),params:{documentId:ref.id},
    data:{before:{exists:false},after:await ref.get()}};
  await Promise.all([f.auditarRoles.run(event),f.auditarRoles.run(event)]);
  assert.equal((await db.collection("logs").where("idDocumento","==",ref.id).get()).size,1);
});

test("Mil aperturas del bloque de noticias con 25 lectores simultáneos", async t => {
  const boletin = db.collection("boletin");
  const batch = db.batch();
  for(let i=0;i<50;i++) batch.set(boletin.doc("carga-"+i),{estado:"publicada",fechaPublicacion:i});
  await batch.commit();
  const noticias = boletin.where("estado","==","publicada").orderBy("fechaPublicacion","desc").limit(2);
  const tiempos = [];
  for(let inicio=0;inicio<1000;inicio+=25) {
    await Promise.all(Array.from({length:25},async () => {
      const antes = performance.now();
      assert.equal((await noticias.get()).size,2);
      tiempos.push(performance.now()-antes);
    }));
  }
  tiempos.sort((a,b)=>a-b);
  t.diagnostic("1000 consultas, 2000 documentos devueltos, p95 local "+tiempos[949].toFixed(1)+" ms");
});

test("Cien likes en una publicación resisten repetición y contención", async () => {
  const padre = db.collection("boletin").doc();
  await padre.set({estado:"publicada",contadorLikes:0});
  const batch = db.batch();
  for(let i=0;i<100;i++) batch.set(padre.collection("likes").doc("usuario-"+i),{});
  await batch.commit();
  for(let i=0;i<100;i+=4) {
    await Promise.all(Array.from({length:4},(_,n)=>f.contarLikesBoletin.run({params:{id:padre.id,item:"usuario-"+(i+n)}})));
  }
  await f.contarLikesBoletin.run({params:{id:padre.id,item:"usuario-0"}});
  assert.equal((await padre.collection("estadisticas").doc("totales").get()).get("contadorLikes"),100);
  assert.equal((await padre.get()).get("contadorLikes"),0);
});
