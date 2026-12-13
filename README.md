# Dotnetions

Una aplicación de código abierto para apoyar un proyecto de software con aportes voluntarios en pesos chilenos. La experiencia de donación es pública y el donante puede usarla sin crear una cuenta en Dotnetions.

**Estado:** diseño inicial y API base en .NET 10. La demo prevista usa pagos simulados en local y Mercado Pago en modo de prueba. El checkout, el frontend y el despliegue AWS tienen su propio backlog.

## Cómo funciona

1. El donante elige un aporte en CLP y abre el checkout alojado por el proveedor.
2. El proveedor notifica a Dotnetions. El backend verifica la notificación y consulta el pago antes de cambiar el estado.
3. La página de retorno muestra el estado de la donación; el historial administrativo lee los datos confirmados en PostgreSQL.

![Arquitectura objetivo de Dotnetions en AWS](docs/diagrams/architecture.png#gh-light-mode-only)
![Arquitectura objetivo de Dotnetions en AWS](docs/diagrams/architecture-dark.png#gh-dark-mode-only)

La API ASP.NET Core y los procesadores asíncronos se diseñan para AWS Lambda. PostgreSQL conserva el registro financiero y DynamoDB guarda una proyección de actividad. SQS desacopla la entrada de webhooks y la publicación de eventos.

## Inicio local

Requiere el [SDK de .NET 10](https://dotnet.microsoft.com/download/dotnet/10.0) y `curl`.

```bash
dotnet run --project src/Dotnetions.Api --no-launch-profile -- --urls http://127.0.0.1:5080
```

En otra terminal, `curl -fsS http://127.0.0.1:5080/health` devuelve `{"status":"ok"}`.

```bash
dotnet build Dotnetions.sln --configuration Release
bash tests/smoke.sh
```

## Documentación

| Documento | Qué contiene |
| --- | --- |
| [Plan de implementación y despliegue](docs/PLAN.md) | Entregas, estructura y pasos para montar la demo |
| [Requisitos funcionales](docs/REQUIREMENTS.md) | Alcance, reglas y criterios de aceptación |
| [Arquitectura](docs/architecture/README.md) | Topología, fronteras, contratos y modelo SQL + NoSQL |
| [Procesos BPMN](docs/diagrams/bpmn/README.md) | Checkout, conciliación del pago y publicación de actividad |
| [Decisiones de arquitectura](docs/adr/README.md) | Razones, consecuencias y condiciones de revisión |
| [Issues](https://github.com/HernanEspinozaDev/dotnetions/issues) | Backlog priorizado y dependencias |

Código bajo [licencia MIT](LICENSE). Consulta [Contribuir](CONTRIBUTING.md) y [Seguridad](SECURITY.md).
