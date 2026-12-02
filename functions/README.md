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
