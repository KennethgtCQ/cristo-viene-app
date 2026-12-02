import {onCall,HttpsError} from "firebase-functions/v2/https";
import {FieldValue,getFirestore, Timestamp} from "firebase-admin/firestore";
import {getAuth} from "firebase-admin/auth";

export const gestionarFamilia=onCall(async ({auth,data})=>{
  if(!auth)throw new HttpsError("unauthenticated","Inicia sesión.");
  const db=getFirestore(), uid=auth.uid, user=db.collection("usuarios").doc(uid);
  const texto=(k:string)=>typeof data[k]==="string"?data[k].trim().slice(0,250):"";
  const ahora=FieldValue.serverTimestamp();
  if(data.accion==="crear"){
    const fam=db.collection("familias").doc(uid);
    await db.runTransaction(async tx=>{
      const [perfil,anterior]=await tx.getAll(user,fam);
      if(perfil.get("activo")!==true)throw new HttpsError("permission-denied","Perfil inactivo.");
      if(anterior.exists)return;
      tx.create(fam,{idCreador:uid,nombre:texto("nombre")||"Mi familia",direccion:{},contactoEmergencia:{},fechaCreacion:ahora,fechaActualizacion:ahora});
      tx.set(user.collection("familias").doc(uid),{estado:"activo",rol:"admin",idFamilia:uid});
      tx.create(fam.collection("miembros").doc(),{idUsuario:uid,nombre:perfil.get("nombre"),primerApellido:perfil.get("primerApellido"),correoElectronico:perfil.get("correoElectronico"),rol:"admin",tipo:"adulto",relacion:"",estado:"activo",fechaCreacion:ahora});
    });return {id:uid};
  }
  const id=texto("familia");
  if(!id||id.includes("/"))throw new HttpsError("invalid-argument","Familia inválida.");
  const fam=db.collection("familias").doc(id);
  if(data.accion==="responder"){
    const inv=fam.collection("invitaciones").doc(uid), espejo=user.collection("invitaciones").doc(id);
    await db.runTransaction(async tx=>{
      const snap=await tx.get(inv);
      if(snap.get("idInvitado")!==uid||snap.get("estado")!=="pendiente"||snap.get("expiraEn").toMillis()<Date.now())throw new HttpsError("failed-precondition","Invitación no disponible.");
      const acepta=data.aceptar===true;
      const respuesta={estado:acepta?"aceptada":"rechazada",respondidoEn:ahora};
      const p=await tx.get(user);
      if(p.get("activo")!==true)throw new HttpsError("permission-denied","Perfil inactivo.");
      tx.update(inv,respuesta);tx.update(espejo,respuesta);
      if(acepta){
        tx.set(user.collection("familias").doc(id),{idFamilia:id,estado:"activo",rol:"miembro"});
        tx.create(fam.collection("miembros").doc(),{idUsuario:uid,nombre:p.get("nombre"),primerApellido:p.get("primerApellido"),correoElectronico:p.get("correoElectronico"),relacion:snap.get("relacionPropuesta"),tipo:"adulto",rol:"miembro",estado:"activo",fechaCreacion:ahora});
      }
    });return {};
  }
  const indice=user.collection("familias").doc(id);
  const requiereAdmin=(s:FirebaseFirestore.DocumentSnapshot)=>{
    if(s.get("estado")!=="activo"||s.get("rol")!=="admin")throw new HttpsError("permission-denied","Requiere administración familiar.");
  };
  requiereAdmin(await indice.get());
  if(data.accion==="invitar"){
    const correo=texto("correo").toLowerCase(),otro=await getAuth().getUserByEmail(correo);
    const destino=db.collection("usuarios").doc(otro.uid);
    await db.runTransaction(async tx=>{
      const [s,actual]=await tx.getAll(indice,destino.collection("familias").doc(id));requiereAdmin(s);
      if((await tx.get(user)).get("activo")!==true)throw new HttpsError("permission-denied","Perfil inactivo.");
      if(actual.get("estado")==="activo")throw new HttpsError("already-exists","Ya pertenece a la familia.");
      const v={idFamilia:id,idInvitado:otro.uid,correoInvitado:correo,idInvitador:uid,relacionPropuesta:texto("relacion"),rolPropuesto:"miembro",estado:"pendiente",fechaCreacion:ahora,expiraEn:Timestamp.fromMillis(Date.now()+7*86400000)};
      tx.set(fam.collection("invitaciones").doc(otro.uid),v);tx.set(destino.collection("invitaciones").doc(id),v);
    });return {};
  }
  const miembroId=texto("id");if(!miembroId||miembroId.includes("/")||!texto("nombre"))throw new HttpsError("invalid-argument","Miembro inválido.");
  const ref=fam.collection("miembros").doc(miembroId);
  await db.runTransaction(async tx=>{
    const [s,m]=await tx.getAll(indice,ref);requiereAdmin(s);
      if((await tx.get(user)).get("activo")!==true)throw new HttpsError("permission-denied","Perfil inactivo.");
    const v={nombre:texto("nombre"),relacion:texto("relacion"),telefono:texto("telefono"),correoElectronico:texto("correo")};
    if(data.accion==="editar"&&m.exists)tx.update(ref,v);
    else if(data.accion==="menor"&&!m.exists)tx.create(ref,{...v,idUsuario:null,tipo:"menor",idUsuarioTutor:uid,rol:"miembro",estado:"activo",fechaCreacion:ahora});
    else throw new HttpsError("failed-precondition","Operación no disponible.");
  });return {};
});
