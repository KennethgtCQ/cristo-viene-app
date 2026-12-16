const assert = require("node:assert/strict");
const {test} = require("node:test");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");

const project = "demo-cristo-viene";
const host = process.env.FIRESTORE_EMULATOR_HOST;
assert.ok(host && /^(localhost|127\.0\.0\.1):\d+$/.test(host), "Requiere el emulador local");
const root = "http://" + host + "/v1/projects/" + project + "/databases/(default)/documents/";
function headers(uid) {
  if (!uid) return {};
  const now = Math.floor(Date.now() / 1000);
  const claims = {sub: uid, user_id: uid, aud: project, iss: "https://securetoken.google.com/" + project,
    iat: now, exp: now + 3600, auth_time: now, firebase: {sign_in_provider: "password"}};
  const encode = obj => Buffer.from(JSON.stringify(obj)).toString("base64url");
  return {Authorization: "Bearer " + encode({alg:"none",typ:"JWT"}) + "." + encode(claims) + "."};
}
test("Permisos de peticiones, autorias y sesiones desactivadas", async () => {
  const app = initializeApp({projectId:project});
  try {
    const db = getFirestore(app);
    const batch = db.batch();
    for (const uid of ["autor","otro","admin"]) {
      batch.set(db.doc("usuarios/" + uid), {activo:true,idRol:uid === "admin" ? "admin" : "usuario"});
    }
    batch.set(db.doc("usuarios/pendiente"), {activo:false, idRol:"usuario", estadoRegistro:"revision"});
    batch.set(db.doc("usuarios/pendiente/preferencias/config"), {notificaciones:{}});
    batch.set(db.doc("autorizacionesParentales/pendiente"), {estado:"revision"});
    for (const [id, visibilidad, esAnonima, idAutor] of [
      ["privada","privada",false,"autor"], ["publica","publica",false,"autor"],
      ["anonima","publica",true,null], ["antigua","publica",true,"autor"]]) {
      batch.set(db.doc("peticionesOracion/" + id), {visibilidad,esAnonima,idAutor});
      batch.set(db.doc("peticionesOracion/" + id + "/comentarios/c"), {idAutor:"autor"});
    }
    batch.set(db.doc("autoriasPeticiones/anonima"), {uid:"autor"});
    await batch.commit();
    async function check(path, uid, expected) {
      const response = await fetch(root + path, {headers:headers(uid)});
      assert.equal(response.status, expected, [path,uid,await response.text()].join(" "));
    }
    await db.doc("peticionesOracion/privada/estadisticas/totales").set({contadorOraciones:1});
    await check("peticionesOracion/privada/estadisticas/totales","otro",403);
    await check("peticionesOracion/privada/estadisticas/totales","autor",200);
    for (const uid of [null,"otro"]) {
      await check("peticionesOracion/privada/comentarios/c",uid,403);
      await check("autoriasPeticiones/anonima",uid,403);
      await check("peticionesOracion/antigua",uid,403);
      await check("peticionesOracion/anonima",uid,200);
    }
    await check("peticionesOracion/privada/comentarios/c","admin",200);
    await check("peticionesOracion/privada/comentarios/c","autor",200);
    await check("autoriasPeticiones/anonima","autor",200);
    await check("usuarios/pendiente","pendiente",200);
    await check("usuarios/pendiente","otro",403);
    await check("usuarios/pendiente/preferencias/config","pendiente",403);
    await check("autorizacionesParentales/pendiente","pendiente",403);
    await check("autorizacionesParentales/pendiente","admin",403);
    const activarPendiente = await fetch(root + "usuarios/pendiente?updateMask.fieldPaths=activo", {
      method: "PATCH",
      headers: {...headers("admin"), "Content-Type": "application/json"},
      body: JSON.stringify({fields: {activo: {booleanValue: true}}}),
    });
    assert.equal(activarPendiente.status, 403, await activarPendiente.text());
    const field = (fieldPath, value) => ({fieldFilter: {
      field: {fieldPath}, op: "EQUAL", value,
    }});
    const query = {from: [{collectionId: "peticionesOracion"}], where: {
      compositeFilter: {op: "AND", filters: [
        field("visibilidad", {stringValue: "publica"}),
        {compositeFilter: {op: "OR", filters: [
          field("esAnonima", {booleanValue: false}),
          {unaryFilter: {op: "IS_NULL", field: {fieldPath: "idAutor"}}},
        ]}},
      ]},
    }};
    const feed = await fetch(root.slice(0,-1) + ":runQuery", {
      method: "POST", headers: {"Content-Type": "application/json"},
      body: JSON.stringify({structuredQuery: query}),
    });
    const results = await feed.json();
    assert.equal(feed.status, 200, JSON.stringify(results));
    assert.deepEqual(results.map(r => r.document.name.split("/").pop()).sort(), ["anonima", "publica"]);
    await db.doc("usuarios/admin").update({activo:false});
    await check("peticionesOracion/privada/comentarios/c","admin",403);
  } finally {await deleteApp(app);}
});
