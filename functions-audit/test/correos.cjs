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
  assert.match(correos[5].html, /Cancelaste tu asistencia/);
  const post = db.doc("boletin/ejemplo-correo");
  await post.set({idAutor:uid, estado:"enRevision", titulo:"Retiro <2026>"});
  await cambiar(fn.correoRevisionBoletin, post, {
    estado:"borrador", idAdminAprobador:"admin", fechaAprobacion:Timestamp.now(),
    motivoRechazo:"Revisar <fecha>\nAgregar hora",
  });
  assert.match(correos[6].html, /Revisar &lt;fecha&gt;<br>Agregar hora/);
  await post.update({estado:"enRevision"});
  await cambiar(fn.correoRevisionBoletin, post, {estado:"borrador"});
  await post.update({estado:"enRevision"});
  await cambiar(fn.correoRevisionBoletin, post, {estado:"publicada", fechaAprobacion:Timestamp.now()});
  assert.match(correos[7].html, /Publicación aprobada/);
  assert.equal(correos.length, 8);
});

test("Avisos transaccionales por transición y destinatario", async t => {
  const db = getFirestore();
  const uid = "avisos-miembro";
  const admin = "avisos-admin";
  const lider = "avisos-lider";
  const email = id => id + "@example.test";
  for (const [id, idRol] of [[uid, "usuario"], [admin, "admin"], [lider, "lider"]]) {
    await getAuth().createUser({uid:id, email:email(id), emailVerified:true});
    await db.doc("usuarios/" + id).set({idRol, activo:true, nombre:id, estadoRegistro:"adulto"});
  }
  const correos = [];
  const original = global.fetch;
  t.mock.method(global, "fetch", async (url, config) => {
    if (url !== "https://api.resend.com/emails") return original(url, config);
    const mensaje = JSON.parse(config.body);
    if (mensaje.to[0].startsWith("avisos-")) {
      correos.push({...mensaje, clave:config.headers["Idempotency-Key"]});
    }
    return new Response("{}");
  });
  let numero = 0;
  async function cambiar(funcion, ref, valores, id = ref.id) {
    const before = await ref.get();
    await ref.set(valores, {merge:true});
    const after = await ref.get();
    await funcion.run({id:"avisos-" + ++numero, params:{uid, id},
      time:new Date().toISOString(), data:{before, after}});
  }
  const perfil = db.doc("usuarios/" + uid);
  const codigo = "024681";
  const idOtp = "avisos-otp";
  await db.doc("otps/" + idOtp).set({
    tipo:"recuperacion", destino:email(uid), idUsuario:uid, expiraEn:Timestamp.fromMillis(Date.now()+60000),
    codigoHash:require("node:crypto").createHash("sha256").update(codigo).digest("hex"),
  });
  const data = {idOtp, codigo, correo:email(uid), nuevaContrasena:"ejemplo-local-17"};
  await fn.cambiarContrasenaConOtp.run({data});
  await assert.rejects(fn.cambiarContrasenaConOtp.run({data}));
  assert.equal(correos.length, 1);
  assert.doesNotMatch(correos[0].html, /024681|ejemplo-local/);
  await cambiar(fn.correoCuenta, perfil, {activo:false});
  await cambiar(fn.correoCuenta, perfil, {activo:true});
  const familia = db.doc("familias/avisos");
  await familia.set({nombre:"Familia Rojas"});
  const inv = familia.collection("invitaciones").doc(uid);
  for (const estado of ["aceptada", "rechazada"]) {
    await inv.set({estado:"pendiente", idInvitado:uid, idInvitador:lider});
    await cambiar(fn.correoInvitacionFamiliar, inv, {estado}, familia.id);
  }
  const ministerio = db.doc("ministerios/avisos");
  await cambiar(fn.correoLiderMinisterio, ministerio, {nombre:"Arte", activo:true, idLider:lider});
  await cambiar(fn.correoLiderMinisterio, ministerio, {descripcion:"Prueba"});
  const miembro = ministerio.collection("miembros").doc(uid);
  await cambiar(fn.correoUnionMinisterio, miembro, {estado:"pendiente", idUsuario:uid, nombre:"Ana"}, ministerio.id);
  await cambiar(fn.correoUnionMinisterio, miembro, {estado:"activo"}, ministerio.id);
  await cambiar(fn.correoUnionMinisterio, miembro, {estado:"removido"}, ministerio.id);
  assert.equal(correos.length, 8);
  await miembro.update({estado:"pendiente"});
  await cambiar(fn.correoUnionMinisterio, miembro, {estado:"removido"}, ministerio.id);
  const evento = db.doc("eventos/avisos");
  await evento.set({activo:true, titulo:"Retiro", fecha:Timestamp.now(), lugar:"Salón 1"});
  await db.doc("usuarios/" + lider + "/preferencias/config").set({notificaciones:{eventosYActividades:false}});
  for (const id of [uid, lider, admin]) {
    await evento.collection("asistentes").doc(id).set({estado:id === admin ? "cancelado" : "confirmado"});
  }
  await cambiar(fn.correoCambiosEvento, evento, {totalAsistentes:2});
  await cambiar(fn.correoCambiosEvento, evento, {lugar:"Salón 2"});
  assert.match(correos.at(-1).text, /Salón 1/);
  assert.match(correos.at(-1).text, /Salón 2/);
  await cambiar(fn.correoCambiosEvento, evento, {activo:false});
  const aporte = db.doc("ofrendas/avisos");
  await db.doc("iniciativas/avisos").set({nombre:"Campamento"});
  await aporte.set({estado:"pendiente", moneda:"CRC", monto:5000, idUsuario:uid, idIniciativa:"avisos"});
  await cambiar(fn.correoOfrendaConfirmada, aporte, {estado:"confirmada", fechaConfirmacion:Timestamp.now()});
  assert.match(correos.at(-1).text, /Campamento/);
  const post = db.doc("boletin/avisos");
  await cambiar(fn.correoPublicacionPendiente, post, {estado:"enRevision", idAutor:uid, titulo:"<demo>"});
  await cambiar(fn.correoPublicacionPendiente, post, {titulo:"Otro"});
  assert.match(correos.at(-1).html, /&lt;demo&gt;/);
  const solicitud = db.doc("autorizacionesParentales/" + uid);
  await solicitud.set({estado:"correo", idSolicitud:"solicitud", correoResponsable:email("avisos-tutor")});
  await cambiar(fn.correoAutorizacionRecibida, solicitud, {estado:"revision", nombreResponsable:"María"});
  assert.deepEqual(correos.slice(0, 13).map(m => m.to[0]), [
    uid, uid, uid, lider, lider, lider, lider, uid, uid, uid, uid, uid, admin,
  ].map(email));
  assert.deepEqual(correos.slice(13).map(m => m.to[0]).sort(), [email(admin), email("avisos-tutor")]);
  assert.equal(new Set(correos.map(m => m.clave)).size, 15);
  assert.equal(new Set(correos.map(m => m.subject)).size, 15);
  for (const mensaje of correos) {
    assert.doesNotMatch(mensaje.html, /{{|}}/);
    assert.match(mensaje.html, /cid:cristo-viene-cabecera/);
    assert.ok(mensaje.text.trim().length > 60);
  }
});
