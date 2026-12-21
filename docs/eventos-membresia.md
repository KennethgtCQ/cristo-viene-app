# Eventos con membresía

El panel administrador permite activar **Membresía** al crear o editar un evento. El líder puede activarla al crear un evento de su ministerio. Los eventos existentes sin el campo `membresia` conservan la confirmación directa.

## Publicación

1. Desde la raíz del proyecto, publica las reglas y las funciones del código `audit` antes de distribuir la aplicación. Revisa los cambios de reglas junto con cualquier cambio de producción pendiente.

```powershell
firebase.cmd deploy --project cv-app-67cf4 --only "firestore:rules,storage"
firebase.cmd deploy --project cv-app-67cf4 --only "functions:audit:solicitarMembresia,functions:audit:guardarDireccionPersonal,functions:audit:sincronizarContactoMiembro"
```

2. Distribuye la aplicación y actualiza el panel web. Las versiones anteriores no pueden confirmar directamente eventos marcados con membresía. La nueva pantalla Dirección necesita la función de guardado.
3. Activa la opción en un evento de prueba. Comprueba en Android e iOS la cámara, la galería, los cambios en el resumen y la confirmación. Al volver al evento debe estar disponible Agregar al calendario.

## Datos y privacidad

- El envío crea o actualiza `miembros/{uid}` y guarda el último evento, las respuestas y la ruta de una foto privada. La asistencia individual permanece en `eventos/{idEvento}/asistentes/{uid}`. Cancelar la asistencia conserva la solicitud. La inscripción no concede roles ni implica una aprobación administrativa.
- La foto se comprime a PNG de hasta 500 KiB. Solo el titular activo y los administradores pueden leerla. Las reglas bloquean la escritura directa de solicitudes y fotos desde el cliente.
- La dirección personal se guarda en `usuarios/{uid}.direccion`. Si falta, se utiliza como punto de partida la dirección familiar. Guardar desde Información familiar también actualiza la familia seleccionada si el usuario la administra. El formulario solo actualiza la dirección personal.
- El cambio de teléfono del perfil se refleja en el documento del miembro mediante una función de Firestore. La sincronización es asíncrona.
- Las ubicaciones proceden de [lfbvyo/ubicaciones](https://github.com/lfbvyo/ubicaciones). Las opciones de discipulado y ministerios proceden del formulario entregado. Para actualizar las listas, mantén iguales `assets/data/membresia.json` y `functions-audit/src/membresia.json`. La app distribuye estas opciones en sus recursos locales, incluidos los nombres de los grupos.

## Verificación local

```powershell
flutter test test/membresia_test.dart
npm.cmd --prefix functions-audit run build
firebase.cmd emulators:exec --only "firestore,auth,storage" --project demo-cristo-viene "node --test functions-audit/test/membresia.cjs"
```
