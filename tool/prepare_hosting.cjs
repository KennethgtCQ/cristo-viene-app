const {cpSync, existsSync} = require("node:fs");
const {resolve} = require("node:path");
const root = resolve(__dirname, "..");
if (!existsSync(resolve(root, "build/web/index.html"))) {
  throw Error("Compila primero la app con flutter build web.");
}
cpSync(resolve(root, "hosting/biblia"), resolve(root, "build/web/biblia"), {recursive: true});
