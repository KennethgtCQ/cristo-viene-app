const {readFileSync, writeFileSync, mkdirSync, existsSync} = require("node:fs");
const {createHash} = require("node:crypto");
const {resolve} = require("node:path");
const root = resolve(__dirname, "..");
const soloBiblia = process.argv.includes("--solo-biblia");
if (!soloBiblia && !existsSync(resolve(root, "build/web/index.html"))) {
  throw Error("Compila primero la app con flutter build web.");
}
const destino = resolve(root, soloBiblia ? "build/hosting-biblia/biblia" : "build/web/biblia");
mkdirSync(destino, {recursive: true});
const catalogo = require("../assets/data/versiones_biblia.json");
for (const [id, meta] of Object.entries(catalogo)) {
  if (!meta.urlDescarga) continue;
  const nombre = "versos_" + id + ".json";
  const bytes = Buffer.from(readFileSync(resolve(root, "hosting/biblia", nombre), "utf8").replace(/\r\n/g, "\n"));
  if (bytes.length !== meta.tamanioBytes || createHash("sha256").update(bytes).digest("hex") !== meta.checksum) {
    throw Error("El archivo de " + id + " difiere del catálogo.");
  }
  writeFileSync(resolve(destino, nombre), bytes);
  const versionado = resolve(destino, meta.checksum);
  mkdirSync(versionado, {recursive: true});
  writeFileSync(resolve(versionado, nombre), bytes);
}
