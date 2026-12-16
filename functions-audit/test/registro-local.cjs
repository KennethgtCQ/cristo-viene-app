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
  const perfil = db.doc("usuarios/" + idUsuario);
  assert.equal((await perfil.get()).get("activo"), false);
  assert.equal((await perfil.get()).get("estadoRegistro"), "edad");
  assert.equal((await ref.get()).get("registroPendiente"),false);
  await assert.rejects(authFns.registrarConOtp.run(req));
  await authFns.registrarEdad.run({auth: {uid: idUsuario}, data: {fecha: "1990-10-10"}});
  assert.equal((await perfil.get()).get("activo"), true);
});

test("El correo del responsable solo habilita la revisión de la iglesia", async (t) => {
  const uid = "adolescente-google";
  const db = getFirestore();
  const perfil = db.doc(`usuarios/${uid}`);
  const correo = "joven@example.test";
  const adulto = "responsable@example.test";
  const adolescente = {uid, token: {email: correo, firebase: {sign_in_provider: "google.com"}}};
  const admin = {uid: "admin-autorizacion"};
  await db.doc(`usuarios/${admin.uid}`).set({idRol: "admin", activo: true});

  await authFns.asegurarPerfilSocial.run({auth: adolescente});
  const apple = {uid: "adolescente-apple", token: {email: "apple@example.test", firebase: {sign_in_provider: "apple.com"}}};
  await authFns.asegurarPerfilSocial.run({auth: apple});
  assert.equal((await db.doc(`usuarios/${apple.uid}`).get()).get("activo"), false);
  const anio = new Date().getUTCFullYear();
  await assert.rejects(authFns.registrarEdad.run({auth: adolescente, data: {fecha: `${anio - 12}-01-01`}}), {details: "edad-minima"});
  await authFns.registrarEdad.run({auth: adolescente, data: {fecha: `${anio - 15}-01-01`}});
  assert.equal((await perfil.get()).get("activo"), false);
  await assert.rejects(authFns.registrarEdad.run({auth: adolescente, data: {fecha: "1990-10-10"}}), {code: "failed-precondition"});
  await assert.rejects(authFns.enviarAutorizacionParental.run({auth: adolescente, data: {correo}}), {details: "correo-responsable"});

  let enlace;
  const fetchReal = global.fetch;
  t.mock.method(global, "fetch", async (url, options) => {
    if (url !== "https://api.resend.com/emails") return fetchReal(url, options);
    const mensaje = JSON.parse(options.body);
    assert.deepEqual(mensaje.to, [adulto]);
    enlace = new URL(mensaje.text.match(/^https:\/\/\S+$/m)[0]);
    return new Response(null, {status: 200});
  });
  process.env.RESEND_API_KEY = "solo-prueba-local";
  process.env.RESEND_FROM_EMAIL = "registro@example.test";
  await authFns.enviarAutorizacionParental.run({auth: adolescente, data: {correo: adulto}});
  assert.equal(enlace.pathname, "/autorizar-registro");
  const token = enlace.hash.slice(1);
  const solicitud = db.doc(`autorizacionesParentales/${uid}`);
  const idSolicitud = (await solicitud.get()).get("idSolicitud");
  const decision = {id: uid, idSolicitud, aprobar: true, metodo: "presencial"};
  await assert.rejects(authFns.revisarAutorizacionParental.run({auth: admin, data: decision}), {code: "failed-precondition"});

  async function responder(datos) {
    const respuesta = {
      statusCode: 200,
      set() { return this; },
      status(codigo) { this.statusCode = codigo; return this; },
      send() {},
    };
    await authFns.responderAutorizacionParental({headers: {}, method: "POST", body: {
      token, version: "1", nombre: "Responsable de prueba", relacion: "madre",
      correoAdolescente: correo, decision: "autorizar", consentimiento: "si", ...datos,
    }}, respuesta);
    return respuesta.statusCode;
  }
  assert.equal(await responder({consentimiento: undefined}), 400);
  assert.equal(await responder({correoAdolescente: "otro@example.test"}), 400);
  assert.equal(await responder({}), 200);
  assert.equal(await responder({}), 400);
  assert.equal((await perfil.get()).get("estadoRegistro"), "revision");
  assert.equal((await perfil.get()).get("activo"), false);
  await assert.rejects(authFns.revisarAutorizacionParental.run({auth: adolescente, data: decision}), {code: "permission-denied"});
  await assert.rejects(authFns.revisarAutorizacionParental.run({auth: admin, data: {...decision, idSolicitud: "a".repeat(32)}}), {code: "failed-precondition"});
  assert.equal((await authFns.listarAutorizacionesParentales.run({auth: admin}))[0].id, uid);
  await authFns.revisarAutorizacionParental.run({auth: admin, data: decision});
  assert.equal((await perfil.get()).get("activo"), true);
  assert.equal((await perfil.get()).get("estadoRegistro"), "aprobado");
  assert.equal((await solicitud.get()).get("revisadoPor"), admin.uid);
});
