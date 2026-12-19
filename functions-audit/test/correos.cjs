const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createRequire} = require("node:module");
for (const key of ["FIRESTORE_EMULATOR_HOST", "FIREBASE_AUTH_EMULATOR_HOST"]) {
  assert.match(process.env[key] || "", /^(localhost|127\.0\.0\.1):\d+$/);
}
process.env.GCLOUD_PROJECT = "demo-cristo-viene";
process.env.RESEND_API_KEY = "prueba";
process.env.RESEND_FROM_EMAIL = "prueba@example.test";
const fn = require("../../functions/lib/index");
const deps = createRequire(require.resolve("../../functions/package.json"));
const {getAuth} = deps("firebase-admin/auth");
const {getFirestore, Timestamp} = deps("firebase-admin/firestore");

test("Correos de cuenta, familia, eventos y boletín con Resend simulado", async t => {
  const db = getFirestore();
  const uid = "prueba-correos";
  const email = "editor@example.test";
  await getAuth().createUser({uid, email, emailVerified: true});
  const correos = [];
  let primeraClave;
  const original = global.fetch;
  t.mock.method(global, "fetch", async (url, config) => {
    if (url !== "https://api.resend.com/emails") return original(url, config);
    const mensaje = JSON.parse(config.body);
    assert.deepEqual(mensaje.to, [email]);
    assert.doesNotMatch(mensaje.html, /{{|logo-email.png/);
    assert.match(mensaje.html, /cid:cristo-viene-cabecera/);
    assert.ok(config.headers["Idempotency-Key"]);
    if (!primeraClave) {
      primeraClave = config.headers["Idempotency-Key"];
      return new Response("Temporal", {status: 503});
    }
    if (!correos.length) assert.equal(config.headers["Idempotency-Key"], primeraClave);
    correos.push(mensaje);
    return new Response("{}");
  });
  const perfil = db.doc("usuarios/" + uid);
  let numero = 0;
  async function cambiar(funcion, ref, valores, id = "") {
    const before = await ref.get();
    await ref.set(valores, {merge:true});
    const after = await ref.get();
    const evento = {id: String(++numero), params: {uid, id}, time: new Date().toISOString(), data: {before, after}};
    await funcion.run(evento);
    return evento;
  }
  await perfil.set({estadoRegistro:"correo", activo:false});
  await cambiar(fn.correoCuenta, perfil, {estadoRegistro:"rechazado"});
  await cambiar(fn.correoCuenta, perfil, {estadoRegistro:"revision"});
  await cambiar(fn.correoCuenta, perfil, {estadoRegistro:"aprobado", activo:true});
  const alta = await cambiar(fn.correoCuenta, perfil, {
    nombre:"Ana", primerApellido:"Rojas", genero:"mujer", fechaNacimiento:Timestamp.now(),
  });
  await fn.correoCuenta.run(alta);
  assert.equal(correos.length, 3);
  const familia = db.doc("familias/ejemplo-correo");
  await familia.set({nombre:"Rojas"});
  await db.doc("usuarios/invitador-correo").set({nombre:"Luis"});
  const invitacion = familia.collection("invitaciones").doc(uid);
  await cambiar(fn.correoInvitacionFamiliar, invitacion, {
    estado:"pendiente", idInvitado:uid, idInvitador:"invitador-correo",
    expiraEn:Timestamp.fromMillis(Date.now()+86400000),
  }, familia.id);
  await cambiar(fn.correoInvitacionFamiliar, invitacion, {estado:"aceptada"}, familia.id);
  assert.match(correos[3].html, /Luis/);
  const evento = db.doc("eventos/ejemplo-correo");
  await evento.set({titulo:"Retiro", activo:true, fecha:Timestamp.fromDate(new Date("2026-12-21T06:00Z")), horaInicio:"09:00"});
  const asistencia = evento.collection("asistentes").doc(uid);
  await cambiar(fn.correoAsistenciaEvento, asistencia, {estado:"confirmado"}, evento.id);
  await cambiar(fn.correoAsistenciaEvento, asistencia, {estado:"cancelado"}, evento.id);
  assert.match(correos[4].html, /Retiro/);
  const post = db.doc("boletin/ejemplo-correo");
  await post.set({idAutor:uid, estado:"enRevision", titulo:"Retiro <2026>"});
  await cambiar(fn.correoRevisionBoletin, post, {
    estado:"borrador", idAdminAprobador:"admin", fechaAprobacion:Timestamp.now(),
    motivoRechazo:"Revisar <fecha>\nAgregar hora",
  });
  assert.match(correos[5].html, /Revisar &lt;fecha&gt;<br>Agregar hora/);
  await post.update({estado:"enRevision"});
  await cambiar(fn.correoRevisionBoletin, post, {estado:"borrador"});
  await post.update({estado:"enRevision"});
  await cambiar(fn.correoRevisionBoletin, post, {estado:"publicada", fechaAprobacion:Timestamp.now()});
  assert.match(correos[6].html, /Publicación aprobada/);
  assert.equal(correos.length, 7);
});
