import { correoOtp } from "./correoOtp";
import { createHash, randomInt, randomUUID, timingSafeEqual } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { setGlobalOptions } from "firebase-functions/v2";
import { resendApiKey, resendFromEmail } from "./configCorreo";

initializeApp();
setGlobalOptions({ region: "us-central1", maxInstances: 10 });

const db = getFirestore();
const auth = getAuth();
const OTP_TTL_MS = 10 * 60 * 1000;
const OTP_RATE_WINDOW_MS = 15 * 60 * 1000;
const OTP_RATE_MAX = 3;
const OTP_MAX_ATTEMPTS = 5;
const OTP_COLLECTION = "otps";

type OtpKind = "registro" | "recuperacion";
type OtpState = "valido" | "invalido" | "expirado" | "agotado";

function hash(value: string): string {
  return createHash("sha256").update(value).digest("hex");
}

function normalizarCorreo(value: unknown): string {
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", "Destino de correo inválido.");
  }
  const correo = value.trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo)) {
    throw new HttpsError("invalid-argument", "Destino de correo inválido.");
  }
  return correo;
}

function cadena(value: unknown, campo: string): string {
  if (typeof value !== "string" || value.length === 0) {
    throw new HttpsError("invalid-argument", `Falta ${campo}.`);
  }
  return value;
}

async function enviarOtp(correo: string, codigo: string, tipo: OtpKind): Promise<void> {
  const respuesta = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${resendApiKey.value()}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      from: resendFromEmail.value(),
      to: [correo],
      ...correoOtp(tipo, codigo, OTP_TTL_MS / 60000, correo),
    }),
  });

  if (!respuesta.ok) {
    const detalle = await respuesta.text();
    console.error("Resend rechazó el envío OTP", respuesta.status, detalle);
    throw new HttpsError("internal", "No se pudo enviar el código. Intenta más tarde.");
  }
}

async function aplicarLimite(correo: string): Promise<void> {
  const id = hash(correo);
  const ref = db.collection("otpRateLimits").doc(id);
  const ahora = Date.now();

  const permitido = await db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    const datos = snapshot.data();
    const inicio = datos?.inicioEn instanceof Timestamp
      ? datos.inicioEn.toMillis()
      : 0;
    const intentos = inicio > ahora - OTP_RATE_WINDOW_MS
      ? Number(datos?.intentos ?? 0)
      : 0;

    if (intentos >= OTP_RATE_MAX) return false;
    tx.set(ref, {
      destinoHash: id,
      inicioEn: Timestamp.fromMillis(
        inicio > ahora - OTP_RATE_WINDOW_MS ? inicio : ahora,
      ),
      intentos: intentos + 1,
      expiraEn: Timestamp.fromMillis(ahora + 24 * 60 * 60 * 1000),
      actualizadoEn: FieldValue.serverTimestamp(),
    });
    return true;
  });

  if (!permitido) {
    throw new HttpsError(
      "resource-exhausted",
      "Se alcanzó el límite de solicitudes. Intenta más tarde.",
    );
  }
}

function validarEstado(estado: OtpState): void {
  switch (estado) {
    case "valido":
      return;
    case "expirado":
      throw new HttpsError("deadline-exceeded", "El código expiró.");
    case "agotado":
      throw new HttpsError("resource-exhausted", "Se agotaron los intentos.");
    case "invalido":
      throw new HttpsError("invalid-argument", "Código inválido.");
  }
}

async function validarOtp(
  idOtp: string,
  codigo: string,
  tipo: OtpKind,
  consumir: boolean,
  destinoEsperado?: string,
): Promise<{ destino: string; idUsuario: string | null }> {
  const ref = db.collection(OTP_COLLECTION).doc(idOtp);
  const estado = await db.runTransaction(async (tx): Promise<{
    state: OtpState;
    destino?: string;
    idUsuario?: string | null;
  }> => {
    const snapshot = await tx.get(ref);
    if (!snapshot.exists) return { state: "invalido" };
    const datos = snapshot.data()!;
    const reanudar = tipo === "registro" && datos.registroPendiente === true;
    if (datos.tipo !== tipo || (datos.usado === true && !reanudar)) {
      return { state: "invalido" };
    }
    if (destinoEsperado != null && datos.destino !== destinoEsperado) {
      return { state: "invalido" };
    }
    if (!(datos.expiraEn instanceof Timestamp)
      || datos.expiraEn.toMillis() <= Date.now()) {
      tx.update(ref, { usado: true, usadoEn: FieldValue.serverTimestamp() });
      return { state: "expirado" };
    }
    const intentos = Number(datos.intentos ?? 0);
    const maxIntentos = Number(datos.maxIntentos ?? OTP_MAX_ATTEMPTS);
    if (intentos >= maxIntentos) return { state: "agotado" };

    const esperado = Buffer.from(String(datos.codigoHash), "hex");
    const recibido = Buffer.from(hash(codigo), "hex");
    if (esperado.length !== recibido.length || !timingSafeEqual(esperado, recibido)) {
      const siguientes = intentos + 1;
      tx.update(ref, {
        intentos: siguientes,
        ...(siguientes >= maxIntentos ? {
          usado: true,
          usadoEn: FieldValue.serverTimestamp(),
        } : {}),
      });
      return { state: siguientes >= maxIntentos ? "agotado" : "invalido" };
    }

    const idUsuario = tipo === "registro" ? (datos.idUsuario ?? randomUUID()) : datos.idUsuario;
    if (consumir && !reanudar) {
      if (tipo === "registro") tx.set(db.collection("altasPendientes").doc(idUsuario), {correo: datos.destino, expiraEn:Timestamp.fromMillis(Date.now()+86400000)});
      tx.update(ref, { usado: true, usadoEn: FieldValue.serverTimestamp(),
        ...(tipo === "registro" ? {registroPendiente:true,idUsuario} : {}) });
    }
    return {
      state: "valido",
      destino: String(datos.destino),
      idUsuario: typeof idUsuario === "string" ? idUsuario : null,
    };
  });

  validarEstado(estado.state);
  return { destino: estado.destino!, idUsuario: estado.idUsuario ?? null };
}

export const solicitarOtp = onCall({ secrets: [resendApiKey] }, async (request) => {
  const tipo = request.data?.tipo as OtpKind;
  if (tipo !== "registro" && tipo !== "recuperacion") {
    throw new HttpsError("invalid-argument", "Tipo de OTP inválido.");
  }
  if (request.data?.destinoTipo !== "correo") {
    throw new HttpsError("invalid-argument", "Solo se admite OTP por correo.");
  }
  const correo = normalizarCorreo(request.data?.destino);
  await aplicarLimite(correo);

  let idUsuario: string | null = null;
  if (tipo === "registro") {
    try {
      await auth.getUserByEmail(correo);
      throw new HttpsError("already-exists", "No se pudo completar el registro.");
    } catch (error) {
      if (error instanceof HttpsError) throw error;
      if ((error as { code?: string }).code !== "auth/user-not-found") throw error;
    }
  } else {
    try {
      idUsuario = (await auth.getUserByEmail(correo)).uid;
    } catch (error) {
      if ((error as { code?: string }).code !== "auth/user-not-found") throw error;
      // Se crea un OTP ficticio para no revelar si el correo está registrado.
    }
  }


  const codigo = String(randomInt(100000, 1000000));
  const expiraEn = Timestamp.fromMillis(Date.now() + OTP_TTL_MS);
  const otp = db.collection(OTP_COLLECTION).doc();
  const actual = db.collection("otpActivos").doc(hash(tipo + ":" + correo));
  await db.runTransaction(async tx => {
    const previo = (await tx.get(actual)).data()?.idOtp;
    if (previo) {
      const ref = db.collection(OTP_COLLECTION).doc(previo);
      if ((await tx.get(ref)).exists) tx.update(ref,{usado:true,registroPendiente:false});
    }
    tx.set(actual,{idOtp:otp.id,expiraEn});
    tx.create(otp,{
      tipo,
      destino: correo,
      destinoTipo: "correo",
      idUsuario,
      codigoHash: hash(codigo),
      intentos: 0,
      maxIntentos: OTP_MAX_ATTEMPTS,
      usado: false,
      fechaCreacion: FieldValue.serverTimestamp(),
      expiraEn,
      usadoEn: null,
    });
  });

  if (idUsuario != null || tipo === "registro") {
    try {
      await enviarOtp(correo, codigo, tipo);
    } catch (error) {
      await otp.update({ usado: true, usadoEn: FieldValue.serverTimestamp() });
      throw error;
    }
  }

  return { idOtp: otp.id, expiraEn: expiraEn.toMillis() };
});

export const verificarOtp = onCall(async (request) => {
  const idOtp = cadena(request.data?.idOtp, "idOtp");
  const codigo = cadena(request.data?.codigo, "codigo");
  await validarOtp(idOtp, codigo, "recuperacion", false);
  return { valido: true };
});

async function crearPerfilSiFalta(uid: string, correo: string, requiereAlta = false) {
  const ref = db.collection("usuarios").doc(uid);
  await db.runTransaction(async (tx) => {
    if ((await tx.get(ref)).exists) return;
    const alta = db.collection("altasPendientes").doc(uid);
    if (requiereAlta) {
      const pendiente = await tx.get(alta);
      if (pendiente.data()?.correo !== correo) throw new HttpsError("permission-denied", "El perfil no está disponible.");
      tx.delete(alta);
    }
    const ahora = FieldValue.serverTimestamp();
    tx.create(ref, {
      nombre: "",
      primerApellido: "",
      segundoApellido: "",
      correoElectronico: correo,
      telefono: "",
      fotoUrl: "",
      idRol: "usuario",
      activo: false,
      estadoRegistro: "edad",
      fechaRegistro: ahora,
      fechaActualizacion: ahora,
    });
    tx.create(ref
      .collection("preferencias").doc("config"), {
      notificaciones: {
        generales: true,
        eventosYActividades: true,
        noticiasYContenido: true,
      },
      seguridad: { twoFactorActivo: false },
      actualizadoEn: ahora,
    });
  });
}

export const asegurarPerfilSocial = onCall(async (request) => {
  const sesion = request.auth;
  const proveedor = sesion?.token.firebase.sign_in_provider;
  if (!sesion || (proveedor !== "google.com" && proveedor !== "apple.com" && !(proveedor === "password" && sesion.token.email_verified === true))) {
    throw new HttpsError("permission-denied", "Se requiere una sesión verificada.");
  }
  const correo = normalizarCorreo(sesion.token.email);
  await crearPerfilSiFalta(sesion.uid, correo, proveedor === "password");
  return { idUsuario: sesion.uid };
});

export const registrarConOtp = onCall(async (request) => {
  const idOtp = cadena(request.data?.idOtp, "idOtp");
  const codigo = cadena(request.data?.codigo, "codigo");
  const correo = normalizarCorreo(request.data?.correo);
  const contrasena = cadena(request.data?.contrasena, "contrasena");
  if (contrasena.length < 8) {
    throw new HttpsError("invalid-argument", "La contraseña debe tener al menos 8 caracteres.");
  }

  const verificado = await validarOtp(idOtp, codigo, "registro", true, correo);

  const uid = verificado.idUsuario!;
  try {
    await auth.createUser({uid,email:verificado.destino,emailVerified:true,password:contrasena});
  } catch (error) {
    const codigo = (error as {code?: string}).code;
    if (codigo !== "auth/uid-already-exists" && codigo !== "auth/email-already-exists") throw error;
    // Solo reanudar la cuenta que este mismo desafío creó.
    const creada = await auth.getUserByEmail(correo);
    if (creada.uid !== uid) throw new HttpsError("already-exists","No se pudo completar el registro.");
  }
  await crearPerfilSiFalta(uid, correo, true);
  await db.collection(OTP_COLLECTION).doc(idOtp).update({registroPendiente:false});
  return {idUsuario:uid};
});

import {avisarCambioContrasena} from "./avisosCorreo";

export const cambiarContrasenaConOtp = onCall({ secrets: [resendApiKey] }, async (request) => {
  const idOtp = cadena(request.data?.idOtp, "idOtp");
  const codigo = cadena(request.data?.codigo, "codigo");
  const correo = normalizarCorreo(request.data?.correo);
  const nuevaContrasena = cadena(request.data?.nuevaContrasena, "nuevaContrasena");
  if (nuevaContrasena.length < 8) {
    throw new HttpsError("invalid-argument", "La contraseña debe tener al menos 8 caracteres.");
  }

  const verificado = await validarOtp(idOtp, codigo, "recuperacion", true, correo);
  if (verificado.idUsuario == null) return { cambiado: true };

  await auth.updateUser(verificado.idUsuario, { password: nuevaContrasena });
  await auth.revokeRefreshTokens(verificado.idUsuario);
  await db.collection("usuarios").doc(verificado.idUsuario).update({
    fechaActualizacion: FieldValue.serverTimestamp(),
  });
  await avisarCambioContrasena(verificado.idUsuario, idOtp).catch(() => {
    console.error("No se pudo entregar el aviso de cambio de clave");
  });
  return { cambiado: true };
});

export {
  actualizarNacimiento,
  enviarAutorizacionParental,
  listarAutorizacionesParentales,
  registrarEdad,
  responderAutorizacionParental,
  revisarAutorizacionParental,
} from "./autorizacionParental";

export {
  correoCuenta, correoInvitacionFamiliar, correoAsistenciaEvento, correoRevisionBoletin,
} from "./correosTransaccionales";

export {
  correoAutorizacionRecibida, correoPublicacionPendiente, correoOfrendaConfirmada,
  correoLiderMinisterio, correoUnionMinisterio, correoCambiosEvento,
} from "./avisosCorreo";
