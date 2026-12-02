// Con credenciales de administrador. Por defecto solo cuenta los documentos pendientes.
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore, FieldPath} = require("firebase-admin/firestore");
async function main() {
  const app = initializeApp({projectId: process.env.GCLOUD_PROJECT || "cv-app-67cf4"});
  const db = getFirestore(app);
  const aplicar = process.argv.includes("--aplicar");
  let total = 0;
  try {
    const base = db.collection("peticionesOracion").where("esAnonima","==",true)
      .orderBy(FieldPath.documentId()).limit(200);
    let cursor;
    while (true) {
      const page = await (cursor ? base.startAfter(cursor) : base).get();
      if (page.empty) break;
      for (const doc of page.docs) {
        if (!doc.get("idAutor")) continue;
        total++;
        if (!aplicar) continue;
        await db.runTransaction(async tx => {
          const ref = db.collection("autoriasPeticiones").doc(doc.id);
          const [actual, autoria] = await tx.getAll(doc.ref,ref);
          const uid = actual.get("idAutor");
          if (!actual.exists || !actual.get("esAnonima") || !uid) return;
          if (autoria.exists && autoria.get("uid") !== uid) throw Error("Autoría en conflicto.");
          tx.set(ref,{uid});
          tx.update(doc.ref,{idAutor:null,autorNombre:"",autorFotoUrl:""});
        });
      }
      cursor = page.docs.at(-1);
    }
    console.log(aplicar ? "Procesadas:" : "Pendientes:",total);
  } finally { await deleteApp(app); }
}
main().catch(error=>{console.error(error.message);process.exitCode=1;});
