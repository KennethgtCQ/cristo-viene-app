const {test} = require("node:test");
const assert = require("node:assert/strict");
assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):\d+$/);
process.env.GCLOUD_PROJECT = "demo-cristo-viene";
if (process.env.FIREBASE_STORAGE_EMULATOR_HOST) {
  assert.match(process.env.FIREBASE_STORAGE_EMULATOR_HOST,/^(localhost|127\.0\.0\.1):\d+$/);
  process.env.FIREBASE_CONFIG=JSON.stringify({projectId:process.env.GCLOUD_PROJECT,storageBucket:"demo-cristo-viene.appspot.com"});
}
const fn = require("../lib/index");
const {getFirestore} = require("firebase-admin/firestore");
const {getStorage} = require("firebase-admin/storage");
const catalogo = require("../lib/membresia.json");

test("Catálogo local idéntico al del servidor", () => {
  assert.deepEqual(catalogo,require("../../assets/data/membresia.json"));
});

test("Membresía valida los datos, confirma una vez y sincroniza el contacto",async t=>{
  const db=getFirestore();
  const fotos=new Set();
  const bucket={file(name){return {name,bucket,save:async()=>fotos.add(name),delete:async()=>fotos.delete(name)};}};
  t.mock.method(getStorage(),"bucket",()=>bucket);
  const uid="prueba-miembro", auth={uid};
  const perfil=db.doc("usuarios/"+uid);
  const evento=db.doc("eventos/ingreso");
  const miembro=db.doc("miembros/"+uid);
  const asistencia=evento.collection("asistentes").doc(uid);
  await perfil.set({activo:true,nombre:"Prueba"});
  await miembro.delete();
  await asistencia.delete();
  await evento.set({activo:true, membresia:true,contadorAsistentes:0});
  const direccion={provincia:"San José",canton:"Central",distrito:"Carmen"};
  const data={idEvento:evento.id,civil:"Soltero",telefono:"88881111",direccion,asiste:"03/21",
    recibe:true,da:false,bautizado:true,sirve:false,grupos:[catalogo.grupos[0]],ministerios:["Musical"],
    foto:"iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aXz8AAAAASUVORK5CYII="};
  const enviar=datos=>fn.solicitarMembresia.run({auth,data:datos});
  for(const cambio of [{telefono:"123"},{grupos:[]},{direccion:{...direccion,distrito:"Orosi"}},{foto:""}]){
    await assert.rejects(enviar({...data,...cambio}),{code:"invalid-argument"});
  }
  assert.equal((await asistencia.get()).exists,false);
  await Promise.all([enviar(data),enviar(data)]);
  assert.equal((await evento.get()).get("contadorAsistentes"),1);
  assert.equal((await asistencia.get()).get("estado"),"confirmado");
  assert.deepEqual((await perfil.get()).get("direccion"),direccion);
  assert.deepEqual((await miembro.get()).get("ministerios"),[]);
  assert.equal(fotos.size,1);
  assert(fotos.has((await miembro.get()).get("fotoRuta")));
  const nueva={...direccion,distrito:"Merced"};
  await fn.guardarDireccionPersonal.run({auth,data:{direccion:nueva}});
  assert.deepEqual((await miembro.get()).get("direccion"),nueva);
  const before=await perfil.get();
  await perfil.update({telefono:"77777777"});
  const after=await perfil.get();
  await perfil.update({telefono:"88889999"});
  await fn.sincronizarContactoMiembro.run({params:{uid},data:{before,after}});
  assert.equal((await miembro.get()).get("telefono"),"88889999");
  const historial=miembro.collection("formulariosMiembro");
  const primero=await miembro.get();
  const otra=db.doc("eventos/segunda");
  await otra.set({activo:true,membresia:true,titulo:"Segunda"});
  await otra.collection("asistentes").doc(uid).delete();
  await enviar({...data,idEvento:"segunda",telefono:"88889999"});
  const actual=await miembro.get();
  assert(actual.get("fechaCreacion").isEqual(primero.get("fechaCreacion")));
  assert(actual.get("prefijos").includes("88889"));
  assert.equal((await historial.get()).size,2);
  assert.equal((await historial.where("idEvento","==","ingreso").get()).docs[0].get("telefono"),"88881111");
  assert.equal(fotos.size,2);
});

test("Reglas: solo la función confirma membresía y otros usuarios no leen solicitudes",async()=>{
  const host=process.env.FIREBASE_AUTH_EMULATOR_HOST;
  assert.match(host || "",/^(localhost|127\.0\.0\.1):\d+$/);
  const alta=await fetch("http://"+host+"/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo",{
    method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({returnSecureToken:true})
  });
  const {localId:uid,idToken}=await alta.json();
  assert(uid && idToken);
  const db=getFirestore();
  await db.doc("usuarios/"+uid).set({activo:true,idRol:"usuario"});
  await db.doc("miembros/otro").set({telefono:"88888888"});
  const raiz="projects/demo-cristo-viene/databases/(default)/documents";
  const url="http://"+process.env.FIRESTORE_EMULATOR_HOST+"/v1/"+raiz;
  const headers={Authorization:"Bearer "+idToken,"Content-Type":"application/json"};
  assert.equal((await fetch(url+"/miembros/otro",{headers})).status,403);
  const rutaHistorial="/miembros/otro/formulariosMiembro/uno";
  await db.doc(rutaHistorial.slice(1)).set({idEvento:"ingreso"});
  assert.equal((await fetch(url+rutaHistorial,{headers})).status,403);
  await db.doc("usuarios/"+uid).update({idRol:"admin"});
  assert.equal((await fetch(url+rutaHistorial,{headers})).status,200);
  assert.equal((await fetch(url+rutaHistorial,{headers,method:"DELETE"})).status,403);
  await db.doc("usuarios/"+uid).update({idRol:"usuario"});
  const storageHost=process.env.FIREBASE_STORAGE_EMULATOR_HOST;
  if (storageHost) {
    const bucket=getStorage().bucket();
    const archivo=bucket.file("miembros/"+uid+"/foto.png");
    await archivo.save(Buffer.from("foto privada"),{resumable:false,contentType:"image/png"});
    const uri="http://"+storageHost+"/v0/b/"+bucket.name+"/o/"+encodeURIComponent(archivo.name)+"?alt=media";
    assert.equal((await fetch(uri)).status,403);
    assert.equal((await fetch(uri,{headers})).status,200);
    await archivo.delete();
  }
  for(const membresia of [false,true]){
    const ruta="eventos/prueba-reglas-"+membresia;
    await db.doc(ruta).set({activo:true,contadorAsistentes:0,membresia});
    const name=raiz+"/"+ruta;
    const writes=[
      {update:{name,fields:{contadorAsistentes:{integerValue:"1"}}},updateMask:{fieldPaths:["contadorAsistentes"]}},
      {update:{name:name+"/asistentes/"+uid,fields:{estado:{stringValue:"confirmado"}}},
       updateTransforms:[{fieldPath:"fechaCreacion",setToServerValue:"REQUEST_TIME"}]},
    ];
    const res=await fetch(url+":commit",{method:"POST",headers,body:JSON.stringify({writes})});
    assert.equal(res.status,membresia?403:200,await res.text());
  }
});
