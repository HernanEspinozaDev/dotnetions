# Contribuir

Vincula el PR con el issue, explica qué cambia para el usuario e incluye evidencia de los criterios de aceptación. Usa datos ficticios en capturas, fixtures y logs.

Para revisar la base ejecuta `dotnet build Dotnetions.sln --configuration Release` y `bash tests/smoke.sh`. Si cambias un flujo, actualiza su requisito y BPMN. Registra decisiones de infraestructura con un ADR. Mantén las credenciales de prueba en configuración local o en el gestor de secretos del entorno.
