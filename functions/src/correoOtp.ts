import { readFileSync } from "node:fs";
import { join } from "node:path";

const logos = [
  { filename: "cristo-viene-horizontal.png", content_id: "cristo-viene-cabecera" },
  { filename: "logo-negro.png", content_id: "cristo-viene-pie" },
].map((logo) => ({
  ...logo,
  content_type: "image/png",
  content: readFileSync(join(__dirname, "..", "email-assets", logo.filename)).toString("base64"),
}));

export function correoOtp(tipo: "registro" | "recuperacion", codigo: string, minutos: number) {
  const titulo = tipo === "registro" ? "Verifica tu correo" : "Recupera tu contraseña";
  const instruccion = tipo === "registro"
    ? "Ingresa este código en la app para crear tu cuenta."
    : "Ingresa este código en la app para elegir una nueva contraseña.";
  const vigencia = `El código vence en ${minutos} minutos. No lo compartas con nadie.`;
  const pie = "Si no solicitaste este código, puedes ignorar este correo.";
  return {
    attachments: logos,
    subject: `${titulo} · Cristo Viene`,
    text: `${titulo}\n\n${instruccion}\n\n${codigo}\n\n${vigencia}\n\n${pie}`,
    html: `<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<body style="margin:0;background:#fff;color:#282723;font:16px/1.5 Arial,sans-serif">
<table role="presentation" width="100%" bgcolor="#ffffff"><tr><td align="center" style="padding:24px 12px">
<table role="presentation" width="100%" style="max-width:520px;border-top:5px solid #D8B24B"><tr><td style="padding:24px 16px">
<img src="cid:cristo-viene-cabecera" alt="Cristo Viene" width="200" style="display:block;width:200px;max-width:100%;height:auto;margin:0 auto">
<h1 style="font-size:26px;margin:30px 0 8px">${titulo}</h1><p>${instruccion}</p>
<p style="text-align:center;border:2px solid #D8B24B;padding:16px;font:bold 32px monospace;letter-spacing:5px">${codigo}</p>
<p>${vigencia}</p><p style="border-top:1px solid #ddd;padding-top:18px;font-size:14px">${pie}</p>
<img src="cid:cristo-viene-pie" alt="" width="120" style="display:block;width:120px;max-width:100%;height:auto;margin:24px auto 0">
</td></tr></table></td></tr></table></body></html>`,
  };
}
