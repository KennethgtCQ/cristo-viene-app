import {FieldValue} from "firebase-admin/firestore";

export function prefijos(m: FirebaseFirestore.DocumentData) {
  const nombre = [m.nombre,m.primerApellido,m.segundoApellido].filter(Boolean).join(" ");
  const claves = new Set<string>();
  for (const campo of [nombre,...nombre.split(/\s+/),m.correoElectronico,String(m.telefono??"").replace(/\D/g,"")]) {
    const v=String(campo??"").trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"").slice(0,64);
    for(let i=1;i<=v.length && claves.size<512;i++) claves.add(v.slice(0,i));
  }
  return [...claves];
}

// La ficha previa solo permite conservar la última solicitud conocida.
export function conservarAnterior(tx:FirebaseFirestore.Transaction, previo:FirebaseFirestore.DocumentSnapshot, titulo:string) {
  const datos=previo.data();
  if(!datos || datos.conHistorial) return;
  const registro={...datos,idUsuario:previo.id,tituloEvento:titulo,prefijos:prefijos(datos)};
  tx.set(previo.ref.collection("formulariosMiembro").doc("inicial"),{
    ...registro, recuperado:true,
    fechaCreacion: datos.fechaActualizacion ?? datos.fechaCreacion ?? FieldValue.serverTimestamp(),
  });
}
