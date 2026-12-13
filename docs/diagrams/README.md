# Diagramas

La [arquitectura interactiva local](architecture.html) es un archivo HTML autocontenido. El [HTML fuente](architecture.template.html) usa la plantilla de [stack-diagram](https://github.com/caru-ini/stack-diagram). Las dos imágenes del README se renderizan desde ese HTML en Chromium.

Para regenerarlas, instala la skill tal como está fijada en `skills-lock.json` y sigue sus pasos de descarga de iconos, compilación y renderizado. El documento usa iconos AWS con claves `aws`, `amplify`, `api`, `lambda`, `sqs`, `dynamodb` y `cloudwatch`; `postgres` es PostgreSQL y `user` y `payment` son los pictogramas genéricos de persona y servidor. Los iconos de producto pertenecen a sus titulares. Las fuentes incorporadas son Geist y JetBrains Mono, bajo SIL Open Font License. Consulta las [licencias de terceros](licenses/).

Los [procesos BPMN](bpmn/README.md) tienen archivos XML editables y vistas SVG exportadas con bpmn-js.
