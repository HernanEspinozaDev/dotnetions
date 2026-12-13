# Plan de implementación y despliegue

El primer objetivo es demostrar un aporte anónimo de prueba de extremo a extremo, con un rastro verificable en SQL y NoSQL. La estructura inicial y el endpoint de salud ya están en el repositorio. El [backlog público](https://github.com/HernanEspinozaDev/dotnetions/issues) ordena la implementación. [#1 · Persistencia local](https://github.com/HernanEspinozaDev/dotnetions/issues/1) y [#2 · Prueba de Amplify PostgreSQL](https://github.com/HernanEspinozaDev/dotnetions/issues/2) pueden ejecutarse en paralelo.

| Entrega | Contenido | Evidencia |
| --- | --- | --- |
| 0 · Base | Solución .NET, CI, documentación, BPMN e issues | `/health` responde y CI compila |
| 1 · Fundamentos | PostgreSQL local y validación de conexión administrada, modelo y migraciones | Migraciones reproducibles y ADR completado con la prueba AWS |
| 2 · Aporte | Landing, intención anónima, adaptador de checkout y retorno | Demo local con proveedor simulado y prueba en sandbox |
| 3 · Conciliación | Firma, cola, consulta canónica, transición SQL, outbox y DynamoDB | Evidencia de duplicados, errores temporales y recuperación desde DLQ |
| 4 · Operación | Historial y totales administrativos, CDK, observabilidad y pipeline de demo | Demo AWS, smoke test, actualización y limpieza documentadas |
| 5 · Evolución | Correo optativo y evaluación de despliegues independientes | Prueba de consentimiento, reintento y deduplicación |

## Distribución del código

| Ruta | Responsabilidad |
| --- | --- |
| `src/Dotnetions.Api/` | API ASP.NET Core. Módulos por capacidad a medida que se implementen. |
| `src/Dotnetions.Workers.*` | Proyectos futuros para webhook, conciliación, outbox y actividad, según fronteras de despliegue. |
| `frontend/` | Frontend React/TypeScript y configuración de la versión estática. |
| `infrastructure/` | App CDK en C# y configuración de Amplify por entorno. |
| `tests/` | Prueba de arranque actual, futuras suites unitarias y de integración. |
| `docs/` | Requisitos, arquitectura, ADR, material gráfico y modelos BPMN. |

## Entorno local

Hoy se puede ejecutar la API siguiendo el [README](../README.md). La siguiente entrega incorpora Docker Compose con PostgreSQL y DynamoDB Local, credenciales locales de ejemplo y migraciones. Las pruebas de cola usan dobles de prueba para la lógica y una integración en sandbox para validar SQS y el mapeo Lambda. El proveedor simulado permite ensayar estados sin acceder a Mercado Pago.

## Demo en AWS

Secuencia para ejecutar cuando el CDK y el frontend estén implementados:

1. Identificar la Región seleccionada en **AWS Settings → View all projects → Overview → Additional Info** y comprobar el plan y disponibilidad de servicios. Confirmar también disponibilidad del sandbox del proveedor e integrar únicamente credenciales de prueba.
2. Resolver el [ADR de PostgreSQL](adr/README.md#adr-002--postgresql--dynamodb). Preparar una base de demo separada y migraciones versionadas. Los secretos se inyectan mediante Secrets Manager y referencias de entorno.
3. Ejecutar `dotnet test` y compilar los artefactos Lambda. En el futuro proyecto CDK, ejecutar `cdk synth` y `cdk diff` para el entorno demo. Revisar cambios de recursos persistentes y configurar el límite de gasto en AWS Settings.
4. Desplegar stacks en la Región seleccionada con un rol de demo. Configurar CORS, orígenes y URLs exactos, la URL de API en la SPA y el webhook HTTPS de prueba. El CI automático permanece sin permisos de despliegue; la entrega usa un workflow manual y OIDC para el entorno demo.
5. Comprobar salud, cargar la landing, completar una donación de prueba, repetir el webhook y comprobar un único aporte confirmado. Ensayar fallo temporal, reintento, lag de proyección y alerta de DLQ.
6. Registrar versiones y evidencia ficticia. Para rollback, usar el último artefacto compatible y migraciones compatibles entre versiones. Cerrar la demo retirando la URL, desactivando credenciales de prueba y revisando stacks y recursos retenidos, incluida la rama Amplify, logs y respaldos. El borrado de datos persistentes se autoriza por separado.

## Variables previstas

| Variable | Uso |
| --- | --- |
| `AWS_REGION` | Región seleccionada en el proyecto AWS |
| `DOTNETIONS_ENVIRONMENT` | Nombre del entorno |
| `DOTNETIONS_API_ORIGIN` | URL pública exacta de la API para el frontend |
| `DOTNETIONS_WEB_ORIGIN` | Origen exacto permitido y base de URLs de retorno |
| `DOTNETIONS_PAYMENT_MODE` | `fake` en local o `sandbox` en demo |
| `DOTNETIONS_PAYMENT_SECRET_ARN` | Referencia al secreto de integración, resuelto en runtime |

Estimar costo con el tráfico de demo y la Región seleccionada, incluyendo compute PostgreSQL, almacenamiento, respaldos, peticiones, logs y recursos retenidos. Los servicios administrados pueden facturar aunque la API reciba pocas visitas. [AWS Pricing Calculator](https://calculator.aws/)
