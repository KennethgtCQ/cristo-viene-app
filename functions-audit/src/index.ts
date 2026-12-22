import {createHash} from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { Timestamp, getFirestore } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions/v2";
import { onDocumentWritten } from "firebase-functions/v2/firestore";

initializeApp();
setGlobalOptions({ region: "us-central1", maxInstances: 10 });

const db = getFirestore();
type ColeccionAuditable =
  | "ofrendas"
  | "usuarios"
  | "boletin"
  | "peticionesOracion"
  | "familias"
  | "bancosSinpe"
  | "iniciativas"
  | "ministerios"
  | "roles";

const camposAuditables: Record<ColeccionAuditable, string[]> = {
  ofrendas: ["idIniciativa", "estado", "monto", "moneda", "fecha"],
  usuarios: ["idRol", "activo", "fechaActualizacion"],
  boletin: ["estado", "titulo", "idCategoria", "fechaPublicacion", "fechaActualizacion"],
  peticionesOracion: ["visibilidad", "idTipo", "fechaActualizacion"],
  familias: ["activo", "fechaActualizacion"],
  bancosSinpe: ["nombre", "nombreCorto", "activo", "orden"],
  iniciativas: ["nombre", "activo", "orden", "metaMonto", "montoRecaudado"],
  ministerios: ["nombre", "activo", "publico", "idCategoria", "idLider"],
  roles: ["nombre", "permisos", "activo"],
};

function convertir(valor: unknown): unknown {
  if (valor instanceof Timestamp) return valor.toDate().toISOString();
  if (valor instanceof Date) return valor.toISOString();
  if (Array.isArray(valor)) return valor.map(convertir);
  if (valor != null && typeof valor === "object") {
    return Object.fromEntries(
      Object.entries(valor as Record<string, unknown>).map(([key, item]) => [key, convertir(item)]),
    );
  }
  return valor;
}

function registrarCambio(coleccion: ColeccionAuditable) {
  return async (event: any): Promise<void> => {
    const anterior = event.data?.before.exists
      ? event.data.before.data() as Record<string, unknown>
      : null;
    const nuevo = event.data?.after.exists
      ? event.data.after.data() as Record<string, unknown>
      : null;
    if (anterior == null && nuevo == null) return;

    const campos = camposAuditables[coleccion];
    const datosAnteriores = anterior == null ? null : Object.fromEntries(
      campos.filter((campo) => anterior[campo] !== undefined)
        .map((campo) => [campo, convertir(anterior[campo])]),
    );
    const datosNuevos = nuevo == null ? null : Object.fromEntries(
      campos.filter((campo) => nuevo[campo] !== undefined)
        .map((campo) => [campo, convertir(nuevo[campo])]),
    );
    const camposCambiados = campos.filter((campo) =>
      JSON.stringify(datosAnteriores?.[campo] ?? null)
        !== JSON.stringify(datosNuevos?.[campo] ?? null),
    );
    if (anterior && nuevo && camposCambiados.length === 0) return;
    const actor = nuevo?.idUsuarioActualizacion ?? nuevo?.idAutor ?? nuevo?.idUsuario
      ?? anterior?.idUsuarioActualizacion ?? anterior?.idAutor ?? anterior?.idUsuario
      ?? (coleccion === "usuarios" ? String(event.params.documentId) : null);

    const id = createHash("sha256").update(event.source + "/" + event.id).digest("hex");
    const dias = Number(process.env.AUDIT_RETENTION_DAYS);
    const fecha = Timestamp.fromDate(new Date(event.time));
    await db.collection("logs").doc(id).set({
      coleccion,
      idDocumento: String(event.params.documentId),
      accion: anterior == null ? "crear" : nuevo == null ? "eliminar" : "actualizar",
      idUsuario: typeof actor === "string" ? actor : null,
      datosAnteriores,
      datosNuevos,
      camposCambiados,
      ip: null,
      userAgent: null,
      origen: "cloudFunction",
      fecha,
      ...(Number.isSafeInteger(dias) && dias > 0 ? {expiraEn: Timestamp.fromMillis(fecha.toMillis()+dias*86400000)} : {}),
    });
  };
}

export const auditarOfrendas = onDocumentWritten("ofrendas/{documentId}", registrarCambio("ofrendas"));
export const auditarUsuarios = onDocumentWritten("usuarios/{documentId}", registrarCambio("usuarios"));
export const auditarBoletin = onDocumentWritten("boletin/{documentId}", registrarCambio("boletin"));
export const auditarPeticionesOracion = onDocumentWritten("peticionesOracion/{documentId}", registrarCambio("peticionesOracion"));
export const auditarFamilias = onDocumentWritten("familias/{documentId}", registrarCambio("familias"));
export const auditarBancosSinpe = onDocumentWritten("bancosSinpe/{documentId}", registrarCambio("bancosSinpe"));
export const auditarIniciativas = onDocumentWritten("iniciativas/{documentId}", registrarCambio("iniciativas"));
export const auditarMinisterios = onDocumentWritten("ministerios/{documentId}", registrarCambio("ministerios"));
export const auditarRoles = onDocumentWritten("roles/{documentId}", registrarCambio("roles"));
export { solicitarUnionMinisterio } from "./ministerio";
export { gestionarFamilia } from "./familia";
export { prepararSinpe, confirmarOfrenda } from "./ofrenda";
export { audioPredicaSoundCloud, catalogoPredicasSoundCloud } from "./soundcloud";
export * from "./contenido";
export { dispositivoPush, enviarAvisoPush } from "./push";

export { mantenerPeticiones } from "./vigenciaPeticiones";

export { solicitarMembresia, guardarDireccionPersonal, sincronizarContactoMiembro } from "./solicitudMiembro";
