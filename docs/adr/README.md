# Decisiones de arquitectura

## ADR-001 · Lambda y separación por etapas

**Estado** · Aceptada para el diseño. El MVP usa API Gateway HTTP API, ASP.NET Core en Lambda y workers C# separados para entrada, conciliación y actividad. Reduce infraestructura permanente y deja los límites del dominio visibles. La división en servicios autónomos de reportes y notificaciones se evalúa cuando tengan carga o ciclos de entrega propios. SQS cubre la entrega inicial sin un bus de eventos general.

## ADR-002 · PostgreSQL + DynamoDB

**Estado** · Aceptada la separación. Selección del PostgreSQL administrado pendiente. Los cambios financieros y el outbox comparten transacción PostgreSQL. DynamoDB lee eventos como una proyección reconstituible y de consistencia eventual. Esto permite mostrar ambos modelos de persistencia con responsabilidades propias.

**Puerta de decisión** · Validar Amplify Gen 3 en la Región seleccionada y plan del proyecto. Probar desde Lambda .NET con Npgsql, TLS validado, credenciales temporales del rol de ejecución, renovación y rotación de conexiones, concurrencia y alcance efectivo de acceso. AWS describe que el acceso PostgreSQL documentado entra como `amplify_admin`. Si el acceso amplio persiste y los controles compensatorios no cumplen con la separación del proyecto, o si el flujo de tokens o disponibilidad falla, evaluar Aurora PostgreSQL con Data API y un rol SQL acotado, sujeto a disponibilidad y costo. En local se usa PostgreSQL convencional. [Conexión documentada por AWS](https://docs.aws.amazon.com/amplify/latest/userguide/backend-database-connect.html) · [Aurora Data API](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/data-api.html)

## ADR-003 · Checkout alojado y confirmación asíncrona

**Estado** · Aceptada para el diseño. Mercado Pago Checkout Pro en modo de prueba es el primer proveedor. Un adaptador mantiene sus detalles fuera del dominio. La consulta canónica del proveedor es requisito para confirmar el pago. El ingreso de webhooks, los reintentos e idempotencia se prueban con fixtures ficticias y sandbox. [Checkout Pro Chile](https://www.mercadopago.cl/developers/es/docs/checkout-pro/overview)

## ADR-004 · CDK C# y entrega con OIDC

**Estado** · Aceptada para el diseño. CDK v2 en C# administra los recursos AWS de la API y los workers. Amplify administra su despliegue de hosting y, si pasa la validación, su base administrada. CI compila sin credenciales AWS y la futura entrega asume roles temporales por entorno mediante OIDC. La condición `sub` se ajusta a la identidad efectiva del repositorio y entorno, incluidos IDs inmutables si corresponden. [GitHub OIDC para AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
