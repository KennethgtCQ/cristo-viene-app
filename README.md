# cv_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


## Pruebas de carga y consistencia en local

Desde la raíz, con Node 22, Java 21 o superior, Firebase CLI, Flutter y las dependencias de los dos paquetes instaladas:

```powershell
npm.cmd --prefix functions-audit run test:local
flutter test --no-pub
```

El primer comando compila las dos bases de Functions, prepara los archivos de Biblia y levanta Auth y Firestore en loopback con el proyecto ficticio `demo-cristo-viene`. Las pruebas llaman a los handlers con eventos controlados. El catálogo usa una fuente simulada, el registro usa códigos de prueba y la descarga de NTV se sirve desde el disco. Los emuladores pueden requerir una descarga inicial de herramientas. El comando no despliega ni requiere un proyecto facturable.

La salida incluye documentos devueltos y latencia p95 para 1.000 consultas de noticias con concurrencia 25, conciliación de ofrendas repetidas, contadores con entregas duplicadas, privacidad de peticiones, auditoría, registro interrumpido, caché durante cinco días y descargas de Biblia en paralelo. Los resultados describen la máquina local. Las cuotas, índices compuestos, latencia de red móvil y facturación real requieren validación separada. [Limitaciones del emulador de Firestore](https://firebase.google.com/docs/emulator-suite/connect_firestore#how_the_cloud_firestore_emulator_differs_from_production)

### Compatibilidad al publicar

Publicar archivos bíblicos versionados manteniendo los enlaces anteriores, índices, reglas y Functions antes de distribuir el cliente nuevo. El objeto privado de caché de SoundCloud requiere lectura y escritura de la cuenta de servicio en el bucket. El TTL del catálogo se evalúa cuando un usuario consulta Prédicas.

Los clientes anteriores leen contadores del documento padre. Actualizar la app para ver el total histórico más las interacciones nuevas en estadísticas. Las versiones anteriores también pueden escribir notas directamente en Firestore. La sincronización manual y el almacenamiento local por defecto aplican desde la versión nueva. Los registros SINPE anteriores sin estado ya se incluyeron en el acumulado histórico y requieren conciliación independiente.

El cliente nuevo prescinde de las llamadas a `verificarOtp` y `leerNotificacion`. Los endpoints siguen disponibles para clientes antiguos. En la base de Functions de auditoría se puede definir `AUDIT_RETENTION_DAYS` para aplicar TTL a logs nuevos. Sin un plazo acordado se conserva el historial.
