import { onCall, HttpsError } from "firebase-functions/v2/https";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

export const solicitarUnionMinisterio = onCall(async ({auth,data})=>{
  if(!auth) throw new HttpsError("unauthenticated","Inicia sesión.");
  const id=data?.idMinisterio;
  if(typeof id!=="string" || !id || id.includes("/")) throw new HttpsError("invalid-argument","Ministerio inválido.");
  const db=getFirestore(), perfil=db.collection("usuarios").doc(auth.uid), ministerio=db.collection("ministerios").doc(id);
  const miembro=ministerio.collection("miembros").doc(auth.uid);
  return db.runTransaction(async tx=>{
    const [p,m,s]=await tx.getAll(perfil,ministerio,miembro);
    if(p.get("activo")!==true || m.get("activo")!==true || m.get("publico")!==true) throw new HttpsError("permission-denied","Ministerio no disponible.");
    if(s.exists && s.get("estado")!=="removido")return {estado:s.get("estado")};
    tx.set(miembro,{idUsuario:auth.uid,nombre:p.get("nombre"),primerApellido:p.get("primerApellido"),tipo:"adulto",fotoUrl:p.get("fotoUrl")??"",rol:"miembro",estado:"pendiente",idMiembroFamilia:null,fechaIngreso:null,fechaSolicitud:FieldValue.serverTimestamp(),aprobadoPor:null});
    return {estado:"pendiente"};
  });
});
