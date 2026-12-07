const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createHash} = require("node:crypto");
for (const clave of ["FIRESTORE_EMULATOR_HOST","FIREBASE_AUTH_EMULATOR_HOST"]) {
  assert.match(process.env[clave] || "", /^(localhost|127\.0\.0\.1):\d+$/);
}
process.env.GCLOUD_PROJECT = "demo-cristo-viene";
const authFns = require("../../functions/lib/index");
const {createRequire} = require("node:module");
const deps = createRequire(require.resolve("../../functions/package.json"));
const {getAuth} = deps("firebase-admin/auth");
const {getFirestore,Timestamp} = deps("firebase-admin/firestore");
test("Reanuda un registro interrumpido después de crear la cuenta", async () => {
  const codigo = "432156";
  const correo = "registro@example.test";
  const idUsuario = "registro-interrumpido";
  const db = getFirestore();
  await getAuth().createUser({uid:idUsuario,email:correo,password:"prueba-local-123",emailVerified:true});
  await db.doc("altasPendientes/"+idUsuario).set({correo});
  const ref = db.collection("otps").doc();
  await ref.set({tipo:"registro",destino:correo,usado:true,registroPendiente:true,idUsuario,
    expiraEn:Timestamp.fromMillis(Date.now()+60000),codigoHash:createHash("sha256").update(codigo).digest("hex")});
  const req = {data:{idOtp:ref.id,codigo,correo,contrasena:"prueba-local-123"}};
  await authFns.registrarConOtp.run(req);
  assert.equal((await db.doc("usuarios/"+idUsuario).get()).get("activo"),true);
  assert.equal((await ref.get()).get("registroPendiente"),false);
  await assert.rejects(authFns.registrarConOtp.run(req));
});
