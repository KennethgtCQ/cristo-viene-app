import { readFileSync } from "node:fs";
import { join } from "node:path";

type VariablesOtp = {
  minutos_expiracion: number;
} & Record<`digito_${1 | 2 | 3 | 4 | 5 | 6}`, string>;

export type Plantillas = {
  "autorizacion-pendiente-revision": {
    fecha_solicitud: string;
    nombre_administrador: string;
  };
  "autorizacion-recibida": {
    fecha: string;
    hora: string;
    nombre_responsable: string;
  };
  "contrasena-modificada": {
    fecha: string;
    hora: string;
    nombre: string;
  };
  "cuenta-desactivada": {
    fecha: string;
    nombre: string;
  };
  "cuenta-reactivada": {
    fecha: string;
    nombre: string;
  };
  "evento-actualizado": {
    fecha_evento: string;
    horario: string;
    lugar_evento: string;
    nombre: string;
    nombre_evento: string;
    resumen_cambios: string;
  };
  "evento-asistencia-cancelada": {
    fecha_evento: string;
    horario: string;
    lugar_evento: string;
    nombre: string;
    nombre_evento: string;
  };
  "evento-cancelado": {
    fecha_evento: string;
    horario: string;
    lugar_evento: string;
    nombre: string;
    nombre_evento: string;
  };
  "familia-invitacion-aceptada": {
    fecha_respuesta: string;
    nombre: string;
    nombre_familia: string;
    nombre_invitado: string;
  };
  "familia-invitacion-rechazada": {
    fecha_respuesta: string;
    nombre: string;
    nombre_familia: string;
    nombre_invitado: string;
  };
  "ministerio-aprobada": {
    horario: string;
    lugar: string;
    nombre: string;
    nombre_lider: string;
    nombre_ministerio: string;
  };
  "ministerio-nuevo-lider": {
    descripcion_ministerio: string;
    horario: string;
    lugar: string;
    nombre: string;
    nombre_ministerio: string;
  };
  "ministerio-rechazada": {
    nombre: string;
    nombre_lider: string;
    nombre_ministerio: string;
  };
  "ministerio-solicitud": {
    fecha_solicitud: string;
    nombre_lider: string;
    nombre_ministerio: string;
    nombre_solicitante: string;
  };
  "ofrenda-confirmada": {
    fecha_confirmacion: string;
    moneda: string;
    monto: string;
    nombre: string;
    nombre_iniciativa: string;
  };
  "publicacion-pendiente": {
    fecha_solicitud: string;
    nombre_administrador: string;
    nombre_editor: string;
    tipo_solicitud: string;
    titulo_publicacion: string;
  };
  "registro-otp": VariablesOtp;
  "recuperacion-otp": VariablesOtp;
  "autorizacion-parental": { url_autorizacion: string; horas_expiracion: number };
  "registro-aprobado": object;
  "registro-rechazado": object;
  "publicacion-aprobada": { titulo_publicacion: string; fecha_publicacion: string };
  "publicacion-rechazada": { titulo_publicacion: string; fecha_revision: string; motivo: string };
  bienvenida: { nombre: string };
  "invitacion-familiar": {
    nombre_invitante: string;
    nombre_familia: string;
    fecha_expiracion: string;
  };
  "confirmacion-evento": {
    nombre: string;
    nombre_evento: string;
    fecha_evento: string;
    dia_semana: string;
    dia: string;
    mes: string;
    horario: string;
    lugar_evento: string;
  };
};

const carpeta = join(__dirname, "..", "email-assets", "plantillas");
const logo = {
  filename: "cristo-viene-horizontal.png",
  content_id: "cristo-viene-cabecera",
  content_type: "image/png",
  content: readFileSync(join(carpeta, "cristo-viene-horizontal.png")).toString("base64"),
};
const cache = new Map<string, string>();

function escapar(valor: string | number): string {
  return String(valor).replaceAll("&", "&amp;").replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;").replaceAll('"', "&quot;").replaceAll("'", "&#39;");
}

export function plantillaCorreo<T extends keyof Plantillas>(
  nombre: T, datos: Plantillas[T] & { correo: string },
) {
  let plantilla = cache.get(nombre);
  if (!plantilla) {
    plantilla = readFileSync(join(carpeta, nombre + ".html"), "utf8")
      .replace('src="' + logo.filename + '"', 'src="cid:' + logo.content_id + '"');
    cache.set(nombre, plantilla);
  }
  const variables = new Map(Object.entries(datos));
  const html = plantilla.replace(/{{(\w+)}}/g, (_, clave: string) => {
    const valor = variables.get(clave);
    if (typeof valor !== "string" && typeof valor !== "number") {
      throw new Error(`Falta la variable ${clave} en ${nombre}`);
    }
    if (clave === "url_autorizacion" && !String(valor).startsWith("https://")) {
      throw new Error("Enlace de autorización inválido");
    }
    return clave === "motivo" ? escapar(valor).replace(/\r?\n/g, "<br>") : escapar(valor);
  });
  return { html, attachments: [logo] };
}
