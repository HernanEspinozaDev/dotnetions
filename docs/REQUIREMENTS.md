# Requisitos de Dotnetions

## Alcance y actores

Una campaña activa para financiar un proyecto propio, un beneficiario y CLP. El donante puede aportar anónimamente. La plataforma aloja la experiencia antes y después del pago y delega el cobro a un checkout externo. Los operadores autenticados revisan el registro. La demo usa datos ficticios. Los pagos reales, múltiples beneficiarios, reembolsos automáticos, comprobantes tributarios y proveedores adicionales quedan fuera del MVP.

| ID | Entrega | Requisito y criterios de aceptación |
| --- | --- | --- |
| RF-01 | MVP | **Ver campaña pública.** La landing muestra el destino del aporte, beneficiario, moneda y aviso de prueba. Funciona con teclado y a 320 px de ancho. La API devuelve la campaña activa. |
| RF-02 | MVP | **Crear intención anónima.** Ofrece 1.000, 2.000, 5.000 y 10.000 CLP y monto manual. La API acepta enteros entre 1.000 y 500.000 inclusive, límites iniciales del producto que se revisan contra el sandbox. El donante puede completar el formulario sin identificarse. Maneja errores de rango y campaña cerrada. |
| RF-03 | MVP | **Abrir checkout de prueba.** La API persiste la intención antes de abrir el checkout, usa una referencia interna y devuelve una URL HTTPS del proveedor permitido. Repetir la petición con la misma clave y carga recupera la misma intención. Si cambia la carga para la misma clave, devuelve 409. Un resultado incierto se concilia antes de volver a crear un checkout. |
| RF-04 | MVP | **Recibir y conciliar pagos.** Rechaza firmas inválidas. Para notificaciones válidas responde éxito tras encolarlas; si falla la cola, devuelve un error reintentable. El worker consulta al proveedor y valida referencia, beneficiario, importe y moneda. Aprobaciones duplicadas o antiguas no duplican el aporte ni revierten un pago confirmado. |
| RF-05 | MVP | **Consultar el estado desde el retorno.** Un token opaco habilita una consulta limitada a la propia intención. Se muestran pendiente, confirmado o fallido, con agradecimiento tras confirmación. Parámetros del proveedor y recargas, por sí solos, no cambian el estado. |
| RF-06 | MVP | **Consultar historial administrativo.** Solo un operador autorizado puede filtrar y paginar los aportes por fecha y estado. Devuelve 401 sin identidad y 403 sin permiso. El listado se consulta desde PostgreSQL. |
| RF-07 | MVP | **Ver un resumen de recaudación.** El operador ve cantidad total y suma en CLP de aportes confirmados para el rango elegido. Los duplicados no alteran los totales y el rango usa límites UTC explícitos. |
| RF-08 | MVP | **Mantener un registro de actividad.** Cada evento confirmado genera una proyección idempotente en DynamoDB, consultable por donación para diagnóstico interno. Reprocesar un evento mantiene una entrada. Una discrepancia en la proyección se reconstruye desde el registro SQL. |
| RF-09 | Evolución | **Enviar agradecimiento opcional.** Solo se envía con correo y consentimiento explícito, tras confirmar el aporte. El evento duplicado no inicia un segundo envío. Un fallo de entrega mantiene intacta la donación. |

## Reglas transversales

- **Dinero y estado.** El importe viaja como entero en CLP. PostgreSQL registra `pending`, `confirmed` o `failed`. Una cancelación del navegador solo afecta la pantalla. Un fallo de intento permite otro intento mientras la intención siga pendiente.
- **Privacidad.** El MVP omite nombre y correo. Los tokens de consulta, credenciales, firmas y cuerpos completos del proveedor quedan fuera de logs y eventos públicos.
- **Recuperación.** Entrega asíncrona al menos una vez, reintentos acotados por cola y DLQ. Los cambios de estado y salida de eventos comparten transacción SQL.
- **Verificación.** Demo local reproducible, CI en cada PR y prueba de sandbox con un pago aprobado, uno fallido y un webhook repetido antes de publicar un enlace de demo.
