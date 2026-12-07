const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createServer} = require("node:http");
const {readFileSync} = require("node:fs");
const {resolve} = require("node:path");
const {createHash} = require("node:crypto");
const catalogo = require("../../assets/data/versiones_biblia.json");

test("Descargas concurrentes de NTV desde Hosting preparado, sin salir de localhost", async t => {
  const meta = catalogo.NTV;
  const ruta = new URL(meta.urlDescarga).pathname;
  const bytes = readFileSync(resolve(__dirname,"../../build/hosting-biblia","."+ruta));
  const servidor = createServer((req,res) => {
    if(req.url !== ruta) {res.writeHead(404).end();return;}
    res.writeHead(200,{"Content-Length":bytes.length}).end(bytes);
  });
  await new Promise(resolve => servidor.listen(0,"127.0.0.1",resolve));
  t.after(()=>new Promise(resolve=>servidor.close(resolve)));
  const uri = "http://127.0.0.1:"+servidor.address().port+ruta;
  await Promise.all(Array.from({length:8},async () => {
    const res = await fetch(uri);
    assert.equal(res.status,200);
    const hash = createHash("sha256");
    let total = 0;
    for await (const chunk of res.body) {total+=chunk.length; hash.update(chunk);}
    assert.equal(total,meta.tamanioBytes);
    assert.equal(hash.digest("hex"),meta.checksum);
  }));
  t.diagnostic("8 descargas locales, "+8*bytes.length+" bytes verificados");
});
