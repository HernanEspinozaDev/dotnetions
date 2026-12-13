# Arquitectura

[Diagrama HTML autocontenido](../diagrams/architecture.html) · [BPMN](../diagrams/bpmn/README.md) · [ADR](../adr/README.md)

## Topología objetivo

| Componente | Responsabilidad y conexiones |
| --- | --- |
| Amplify | Aloja la SPA React/TypeScript. El navegador abre el checkout externo y consulta el estado a través de API Gateway. |
| API Gateway HTTP API | Rutas públicas, CORS con orígenes permitidos, límites de entrada y autorización JWT en rutas administrativas. Mercado Pago publica a una ruta dedicada. |
| API .NET 10 | Lambda ASP.NET Core con módulos Campañas, Donaciones, Checkout y Administración. Usa un adaptador de pagos y es dueña junto al conciliador de la escritura del registro SQL. |
| Ingreso de webhooks | Lambda .NET pequeña. Verifica el sobre según el contrato elegido de Checkout Pro y confirma recepción solo después de encolar. Sin conexión a PostgreSQL en el camino de recepción. |
| Conciliador | Lambda .NET consumidora de SQS que consulta el estado canónico en Mercado Pago y aplica la transición y el outbox en una transacción PostgreSQL. |
| Publicador y proyector | EventBridge Scheduler invoca el publicador del outbox. El publicador reclama filas con un arrendamiento, publica a la cola de actividad y marca enviadas tras el ACK de SQS. El proyector aplica escrituras condicionales en DynamoDB. Cada cola tiene su propia DLQ. |
| PostgreSQL | Fuente de verdad para campaña, aportes, pagos y eventos. Candidato inicial: Amplify Gen 3, condicionado a la prueba técnica. |
| DynamoDB | Vista de actividad por donación. Se puede reprocesar a partir del evento persistido en SQL. |
| CloudWatch y Secrets Manager | Logs estructurados, alarmas de error, edad de cola, DLQ y outbox atrasado. Secretos de sandbox disponibles por rol de ejecución, con permisos por recurso donde estén soportados. |

El monorepo comienza con una API modular y workers desplegables por separado. La API y el conciliador son parte de la misma frontera financiera y comparten el modelo SQL. Un sondeo programado frecuente del outbox puede impedir que el cómputo SQL se suspenda. En demo, perfilar la cadencia y desactivar el publicador fuera de las ventanas de prueba. La proyección y una futura entrega de correo consumen eventos, lo que permite separarlas sin acceso al esquema financiero.

## Contratos previstos

| Operación | Acceso y resultado |
| --- | --- |
| `GET /campaigns/{slug}` | Público. Metadatos de campaña activa. |
| `POST /donations` | Público, con `Idempotency-Key`. Persiste intención y devuelve identificador, URL de checkout y token de consulta. Contrato asíncrono `202` mientras se concilia una sesión incierta, `409` si la clave se reaprovecha con otra carga. |
| `GET /donations/{id}/status` | Bearer opaco propio de la intención. Estado mínimo, con `Cache-Control: no-store`. El retorno conserva el token mediante sesión del navegador, fuera de URLs. |
| `POST /webhooks/mercadopago` | Verificación de autenticidad del proveedor sobre su contrato de firma. Almacena en la cola identificadores mínimos para reconsulta. |
| `GET /admin/donations`, `GET /admin/summary` | JWT y permiso de operador. Historial paginado y agregados sobre PostgreSQL. |

## Modelo SQL y NoSQL

| Dato | Clave y consistencia |
| --- | --- |
| `campaigns` | ID, slug único, destino del aporte y estado. |
| `donations` | UUID, campaña, monto entero positivo, moneda CLP, estado y hash del token. Registro de idempotencia único con huella de la carga y forma segura de repetir la respuesta. |
| `payment_attempts` | ID, donación, referencia de checkout, proveedor, ID del pago y estado. Restricción única por proveedor e ID del pago. Transición a confirmado serializada por donación y detección de pagos aprobados adicionales para revisión. |
| `outbox` | UUID de evento, agregado, nombre y versión, marca temporal y estado de publicación. La confirmación y la inserción del evento son atómicas. Repetir el envío tras un fallo posterior al ACK reutiliza el mismo UUID. |
| Tabla DynamoDB | `PK=DONATION#<id>`, `SK=EVENT#<fecha UTC>#<eventId>`. La fecha y el ID provienen del mismo evento en cada reintento. Proyección insertada con condición de inexistencia y sin datos de identificación. |

Las cantidades para el panel se obtienen del registro confirmado en SQL. El proyector y el panel pueden tener distintos tiempos de actualización.

## Infraestructura como código

- **DataStack** reúne DynamoDB y su política de retención. El PostgreSQL de Amplify se aprovisiona con Amplify y se pasa al backend mediante configuración del entorno. Si se usa el fallback de Aurora, queda en el stack de datos.
- **ApplicationStack** contiene constructos para API, funciones, colas y sus DLQ, programación del outbox y permisos entre servicios.
- **MonitoringStack** concentra alarmas y dashboard. Las retenciones y alarmas se parametrizan por entorno. Las dependencias van de observabilidad a aplicación y de aplicación a datos.
- Todos los recursos regionales usan la Región seleccionada en AWS Settings. La base aplica cifrado y políticas de respaldo según el entorno. El despliegue inicial de demo usa una ejecución manual y presupuestos configurados en AWS Settings.

[AWS .NET Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-csharp.html) · [Uso de SQS con Lambda](https://docs.aws.amazon.com/lambda/latest/dg/with-sqs.html) · [Transactional outbox](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html)
