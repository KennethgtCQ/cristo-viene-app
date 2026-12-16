# Cloud Functions de CristoViene

Funciones callable para OTP por correo. El envío se realiza directamente desde
Cloud Functions a la API de Resend; no depende de Firebase Extensions ni de una
colección `/mail`.

## Configuración inicial del proyecto

1. Crear Firestore `(default)` en `us-central1`.
2. Verificar un dominio en Resend y autorizar el remitente que se usará para
   los códigos OTP.
3. Habilitar Email/Password en Firebase Authentication.
4. En la raíz del proyecto, guardar la API key de Resend como secreto de
   Functions con `firebase functions:secrets:set RESEND_API_KEY --project
   cv-app-67cf4`. Ingresar la clave en el prompt seguro; nunca guardarla en el
   código, `.env` versionado ni en la app cliente.
5. Al desplegar por primera vez, definir `RESEND_FROM_EMAIL` con un remitente
   del dominio verificado, por ejemplo `CristoViene <no-reply@tudominio.org>`.
6. En Firestore > TTL, crear estas dos políticas para la base `(default)`:
   - Grupo de colección `otps`, campo `expiraEn`.
   - Grupo de colección `otpRateLimits`, campo `expiraEn`.
7. Instalar dependencias con `npm install`.
8. Construir con `npm run build` y desplegar con `firebase deploy --only
   functions --project cv-app-67cf4`.

Al hacer el primer despliegue, Firebase CLI solicitará el valor de
`RESEND_FROM_EMAIL` si aún no está configurado. El secreto y este remitente
solo se usan en la función de envío. El cliente nunca puede leer `/otps` ni
`/otpRateLimits`; las funciones usan Admin SDK y aplican límites de solicitudes,
expiración e intentos. La validación de expiración se hace en cada llamada; TTL
solo limpia documentos caducados y su activación puede tardar varias horas.

## Autorización de registros de 13 a 17 años

El enlace para la persona responsable abre `/autorizar-registro` en Firebase
Hosting. Por defecto usa el sitio `<project-id>.web.app`. Si se usa otro dominio,
asigna su origen HTTPS a `AUTORIZACION_PARENTAL_ORIGEN` y verifica que sirva el
rewrite de `firebase.json`. El envío reutiliza el secreto y el remitente de Resend.

Despliega las Cloud Functions de la base `default`, las reglas de Firestore y
Hosting al publicar la versión de la app que incluye este flujo. Las versiones
anteriores no incluyen la pantalla para activar un registro nuevo. Prueba el
enlace y la recepción en un correo de prueba antes de abrir el registro.

Para limpiar solicitudes sin responder y límites de envío, configura TTL en
`expiraEn` para `autorizacionesParentales` y `limitesAutorizacionParental`. Los
enlaces vencen a las 48 horas independientemente de TTL. Cuando el responsable
autoriza, se conserva el texto aceptado y el resultado de la verificación de la
iglesia según el plazo que defina la Asociación.
