import { plantillaCorreo } from "./plantillasCorreo";

export function correoOtp(
  tipo: "registro" | "recuperacion", codigo: string, minutos: number, correo: string,
) {
  if (!/^\d{6}$/.test(codigo)) throw new Error("El código debe tener seis dígitos");
  const titulo = tipo === "registro" ? "Verifica tu correo" : "Recupera tu contraseña";
  const instruccion = tipo === "registro"
    ? "Ingresa este código en la app para continuar con tu registro."
    : "Ingresa este código en la app para elegir una nueva contraseña.";
  const vigencia = `El código vence en ${minutos} minutos. No lo compartas con nadie.`;
  const pie = "Si no solicitaste este código, puedes ignorar este correo.";
  return {
    subject: `${titulo} · Cristo Viene`,
    text: `${titulo}\n\n${instruccion}\n\n${codigo}\n\n${vigencia}\n\n${pie}`,
    ...plantillaCorreo(tipo === "registro" ? "registro-otp" : "recuperacion-otp", {
      correo, minutos_expiracion: minutos,
      digito_1: codigo[0], digito_2: codigo[1], digito_3: codigo[2],
      digito_4: codigo[3], digito_5: codigo[4], digito_6: codigo[5],
    }),
  };
}
