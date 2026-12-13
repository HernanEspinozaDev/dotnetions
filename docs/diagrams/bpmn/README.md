# Procesos BPMN

Los archivos `.bpmn` son modelos BPMN 2.0 con información gráfica. Ábrelos en un modelador como bpmn.io o Camunda Modeler para editar tareas, carriles y decisiones. Los modelos describen el comportamiento previsto.

## Aporte y checkout

El donante elige un monto. La API valida la intención y abre el checkout. Si la creación de sesión queda pendiente de conciliación, el flujo termina con ese estado y se puede retomar con la misma clave. El retorno consulta el estado guardado.

[Archivo BPMN editable](checkout.bpmn)

![BPMN de aporte y checkout](checkout.svg)

## Recepción y conciliación

El ingreso verifica la firma y responde tras recibir confirmación de SQS. El conciliador trabaja de forma asíncrona, contrasta la respuesta canónica del proveedor y registra cambios y eventos SQL. Las discrepancias quedan para revisión y los fallos transitorios se reintentan.

[Archivo BPMN editable](reconciliation.bpmn)

![BPMN de recepción y conciliación](reconciliation.svg)

## Publicación y actividad

El publicador releva entradas pendientes y marca publicación después del ACK de SQS. El proyector tolera el reenvío del mismo evento y reporta fallos parciales para reintentar. La DLQ deja los casos agotados disponibles para revisión.

[Archivo BPMN editable](activity.bpmn)

![BPMN de publicación y actividad](activity.svg)
