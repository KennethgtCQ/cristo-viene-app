const {test} = require("node:test");
const assert = require("node:assert/strict");
const {cacheBajoDemanda} = require("../lib/cacheCatalogo");
test("TTL de cinco días, arranque frío, mil lectores y caída del origen", async () => {
  let tiempo = 0, consultas = 0, disponible = true, copia;
  const origen = {
    async actualizar() {
      consultas++;
      if (!disponible) throw Error("sin conexión");
      return ["prédica " + consultas];
    },
    async recuperar() { return copia; },
    async guardar(nueva) { copia = nueva; },
  };
  let leer = cacheBajoDemanda(origen, () => tiempo);
  await Promise.all(Array.from({length:1000},leer));
  assert.equal(consultas,1);
  tiempo = 5*86400000-1;
  leer = cacheBajoDemanda(origen, () => tiempo);
  await leer();
  assert.equal(consultas,1);
  tiempo++;
  assert.equal(consultas,1);
  await Promise.all(Array.from({length:1000},leer));
  assert.equal(consultas,2);
  tiempo += 5*86400000;
  disponible = false;
  assert.deepEqual((await leer()).predicas,["prédica 2"]);
  await leer();
  assert.equal(consultas,3);
});
