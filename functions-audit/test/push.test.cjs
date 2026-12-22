const {test} = require("node:test");
const assert = require("node:assert/strict");
const {permitido, nuevoAviso} = require("../lib/push");

for (const [clave,tipos] of Object.entries({
  generales:["anuncio","recordatorio","oracion","peticion"],
  eventosYActividades:["evento","ministerio","ministerios"],
  noticiasYContenido:["boletin","boletinAprobado","boletinRechazado","publicacion","noticia","versiculo"],
})) {
  test(clave,()=>{
    for(const tipo of tipos){
      assert.equal(permitido(tipo),true);
      assert.equal(permitido(tipo,{[clave]:false}),false);
      assert.equal(permitido(tipo,{generales:false,eventosYActividades:false,noticiasYContenido:false,[clave]:true}),true);
    }
  });
}
test("solo avisos nuevos o reactivados",()=>{
  const nuevo={leida:false}, leido={leida:true};
  assert.equal(nuevoAviso(undefined,nuevo),true);
  assert.equal(nuevoAviso(leido,nuevo),true);
  assert.equal(nuevoAviso(nuevo,nuevo),false);
  assert.equal(nuevoAviso(nuevo,leido),false);
  assert.equal(nuevoAviso(nuevo,undefined),false);
  assert.equal(permitido("desconocido"),false);
});
