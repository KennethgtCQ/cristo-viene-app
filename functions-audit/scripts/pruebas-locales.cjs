const {spawnSync} = require("node:child_process");
const {createServer} = require("node:net");
const {mkdtempSync, writeFileSync, copyFileSync, mkdirSync} = require("node:fs");
const {resolve, join} = require("node:path");
const raiz = resolve(__dirname,"../..");

async function puertoLocal() {
  const servidor = createServer();
  await new Promise((ok,fallo) => servidor.once("error",fallo).listen(0,"127.0.0.1",ok));
  const puerto = servidor.address().port;
  await new Promise(ok=>servidor.close(ok));
  return puerto;
}
function ejecutar(comando,args) {
  const resultado = spawnSync(comando,args,{cwd:raiz,stdio:"inherit",shell:process.platform==="win32"});
  if(resultado.error) throw resultado.error;
  if(resultado.status !== 0) throw Error("Falló "+comando);
}

async function pruebas() {
  ejecutar("npm",["--prefix","functions","run","build"]);
  ejecutar("npm",["--prefix","functions-audit","run","build"]);
  ejecutar("node",["tool/prepare_hosting.cjs","--solo-biblia"]);
  mkdirSync(join(raiz,"build"),{recursive:true});
  const carpeta = mkdtempSync(join(raiz,"build","qa-local-"));
  copyFileSync(join(raiz,"firestore.rules"),join(carpeta,"firestore.rules"));
  copyFileSync(join(raiz,"firestore.indexes.json"),join(carpeta,"firestore.indexes.json"));
  const config = {firestore:{rules:"firestore.rules",indexes:"firestore.indexes.json"},
    emulators:{firestore:{host:"127.0.0.1",port:await puertoLocal(),websocketPort:await puertoLocal()},
      auth:{host:"127.0.0.1",port:await puertoLocal()},ui:{enabled:false}}};
  writeFileSync(join(carpeta,"firebase.json"),JSON.stringify(config));
  const relativo = "build/"+require("node:path").basename(carpeta)+"/firebase.json";
  const suite = "node --test functions-audit/test/*.cjs";
  ejecutar("firebase",["emulators:exec","--config",relativo,"--only","firestore,auth","--project","demo-cristo-viene",
    process.platform==="win32" ? '"'+suite+'"' : suite]);
}
pruebas().catch(error=>{console.error(error.message);process.exitCode=1;});
