// Ejecutar tras compilar, con credenciales ADC. Sin --aplicar solo cuenta pendientes.
const {initializeApp}=require("firebase-admin/app");
const {getFirestore}=require("firebase-admin/firestore");
const {conservarAnterior,prefijos}=require("../lib/indiceMiembros");
initializeApp({projectId:process.env.GOOGLE_CLOUD_PROJECT || "cv-app-67cf4"});
const db=getFirestore();
async function migrar(){
  let cursor, pendientes=0;
  const eventos=new Map();
  const aplicar=process.argv.includes("--aplicar");
  do {
    let q=db.collection("miembros").orderBy("__name__").limit(50);
    if(cursor) q=q.startAfter(cursor);
    const pagina=await q.get();
    for(const doc of pagina.docs){
      if(doc.get("conHistorial")) continue;
      pendientes++;
      if(!aplicar) continue;
      const id=doc.get("idEvento");
      if(id && !eventos.has(id)) eventos.set(id,(await db.collection("eventos").doc(id).get()).get("titulo") || id);
      await db.runTransaction(async tx=>{
        const actual=await tx.get(doc.ref);
        if(!actual.exists || actual.get("conHistorial"))return;
        const tituloEvento=eventos.get(id) || id || "";
        conservarAnterior(tx,actual,tituloEvento);
        tx.update(doc.ref,{tituloEvento,conHistorial:true,prefijos:prefijos(actual.data())});
      });
    }
    cursor=pagina.size===50 ? pagina.docs.at(-1):null;
  }while(cursor);
  console.log(aplicar?"Procesados":"Pendientes",pendientes);
}
migrar().catch(e=>{console.error(e.message);process.exitCode=1;});
