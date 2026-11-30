# F-04 · Recibir mercancía

> **Versión:** 0.1.0  
> **Estado:** borrador  
> **Creador inicial:** Santiago Cabal  
> **Fecha de creación:** 26/11/2026  
> **Última actualización:** 26/11/2026  
> **Requisitos relacionados:** RQF-04  
> **Modelo relacionado:** Tienda, Empleado, RecepcionMercancia, Producto

## 1. Objetivo

Permitir que un empleado de tienda consulte las entregas y cargas de mercancía programadas para su tienda, asuma la recepción de una entrega y complete el proceso de admisión de los productos recibidos.

Al finalizar, la entrega debe quedar registrada como recibida y debe conservar la identificación del empleado que realizó la admisión.

## 2. Actores

- **Empleado:** consulta las entregas programadas, asume una admisión, confirma su identidad y completa la recepción.
- **Canal de admisión:** mecanismo que permite que un solo empleado de la tienda tenga asignada una admisión activa a la vez.
- **Entrega programada:** registro de una carga pendiente de recepción, identificada mediante un número de entrega e información del proveedor, fecha, productos y cantidades.

## 3. Flujo principal

1. El empleado ingresa a la pantalla de Admisión de Mercancía.
2. La aplicación presenta las entregas y cargas programadas para la tienda.
3. Cada entrega muestra su número de identificación, proveedor o sitio de procedencia, fecha y hora programadas, productos y cantidades esperadas, observaciones y estado.
4. El empleado selecciona **Iniciar Admisión de Productos** en la entrega que desea recibir.
5. La aplicación verifica la disponibilidad del canal de admisión. Solo un empleado puede realizar una admisión activa a la vez.
6. Si el canal está disponible, la admisión queda asignada al empleado que inició el proceso. El usuario de la sesión actual se identifica automáticamente como receptor.
7. La aplicación presenta el detalle de la entrega, incluyendo proveedor, fecha programada, número de entrega, productos y cantidades que se esperan recibir.
8. Se verifica el nickname del empleado y, para confirmar la recepción, se solicitan también su correo electrónico y contraseña.
9. El empleado revisa la información de la entrega y registra las observaciones correspondientes, cuando aplique.
10. El empleado selecciona la acción para completar la admisión.
11. Si la verificación es correcta y el proceso se completa, la entrega queda registrada como recibida.
12. El registro conserva la identificación del empleado que realizó la admisión.
13. Si el empleado necesita abandonar una admisión que tiene asignada, puede utilizar la acción **Cancelar / Liberar Turno** para liberar el canal y permitir que otro empleado inicie una admisión.

## 4. Reglas de negocio

- La pantalla presenta las entregas programadas para la tienda del empleado.
- Cada entrega debe poder identificarse mediante un número o código de entrega.
- La información visible de una entrega incluye:
  - Proveedor o procedencia de la carga.
  - Fecha y hora programadas.
  - Productos incluidos.
  - Cantidades esperadas de cada producto.
  - Observaciones de la entrega, cuando existan.
  - Estado de la entrega.
- Las entregas se muestran con anticipación para que los empleados puedan conocer las próximas cargas y organizar su recepción.
- La fecha programada incluye hora para que el empleado pueda reconocer cuándo está prevista la llegada.
- Solo un empleado de la tienda puede tener una admisión activa a la vez.
- Al iniciar una admisión, el empleado de la sesión actual queda asignado automáticamente como receptor.
- La identidad del receptor debe corresponder al empleado que inició sesión y asumió la admisión.
- Para completar la recepción se debe verificar el nickname del empleado y solicitar también correo electrónico y contraseña, según el flujo definido para esta funcionalidad.
- Una admisión completada debe conservar qué empleado la recibió.
- El empleado que tiene asignada una admisión puede liberarla mediante la acción **Cancelar / Liberar Turno**.
- Liberar el turno debe permitir que otro empleado pueda asumir esa admisión posteriormente.
- La acción de liberar turno no debe confundirse con completar la recepción: liberar el turno no registra la entrega como recibida.
- La entrega solo debe quedar completada después de que el empleado confirme la operación y la verificación requerida sea satisfactoria.

## 5. Estados y transiciones

### Estados observados en las entregas

- **Pendiente:** la entrega está programada y todavía no se ha completado su admisión.

La interfaz también muestra un canal de admisión habilitado y un empleado receptor cuando se inicia el proceso. El estado persistente que representa una admisión ocupada no está claramente definido en la información disponible.

### Resultados del proceso

- **Disponible:** la entrega puede ser asumida por un empleado, siempre que el canal de admisión esté libre.
- **En admisión / turno asignado:** un empleado ha iniciado el proceso y tiene asignada la recepción.
- **Completada:** la admisión fue confirmada y queda registrada como recibida.
- **Turno liberado:** el empleado abandona el proceso sin completar la recepción y el canal vuelve a estar disponible.

Los nombres anteriores describen los resultados funcionales esperados; la implementación puede utilizar otros identificadores internos siempre que el comportamiento sea equivalente y se mantenga consistente.

## 6. Criterios de aceptación

```gherkin
# language: es

Característica: Recibir mercancía

  Escenario: Consultar entregas programadas
    Dado que existen entregas programadas para la tienda
    Cuando el empleado ingresa a Admisión de Mercancía
    Entonces la aplicación muestra las entregas disponibles
    Y presenta su número de entrega, proveedor, fecha y hora programadas
    Y presenta los productos y cantidades esperadas

  Escenario: Iniciar la admisión de una entrega disponible
    Dado que existe una entrega pendiente
    Y el canal de admisión está disponible
    Cuando el empleado selecciona "Iniciar Admisión de Productos"
    Entonces la aplicación asigna la admisión al empleado de la sesión actual
    Y muestra el detalle de la entrega que se va a recibir

  Escenario: Impedir dos admisiones simultáneas
    Dado que un empleado tiene una admisión activa
    Cuando otro empleado intenta iniciar una admisión
    Entonces la aplicación no le permite asumir otra admisión simultáneamente
    Y conserva la asignación activa del primer empleado

  Escenario: Mostrar los datos de la entrega durante la admisión
    Dado que el empleado ha iniciado la admisión de una entrega
    Cuando consulta el detalle del proceso
    Entonces puede revisar el proveedor, la fecha programada,
    los productos y las cantidades esperadas

  Escenario: Confirmar la identidad para completar la admisión
    Dado que el empleado ha iniciado una admisión
    Cuando se presenta la confirmación de seguridad
    Entonces se verifica el nickname del empleado
    Y se solicitan su correo electrónico y contraseña para confirmar la recepción

  Escenario: Completar la admisión y registrar al receptor
    Dado que el empleado tiene asignada una admisión
    Y la información de la entrega está disponible
    Cuando confirma su identidad correctamente
    Y selecciona "Completar Admisión"
    Entonces la entrega queda registrada como completada
    Y se conserva la identificación del empleado que la recibió

  Escenario: Liberar una admisión sin completarla
    Dado que el empleado tiene asignada una admisión
    Cuando selecciona "Cancelar / Liberar Turno"
    Entonces la admisión deja de estar asignada a ese empleado
    Y el canal vuelve a estar disponible para otro empleado
    Y la entrega no queda registrada como recibida

  Escenario: Consultar una entrega programada con anticipación
    Dado que existe una entrega cuya fecha y hora son futuras
    Cuando el empleado consulta Admisión de Mercancía
    Entonces la entrega puede visualizarse antes de su hora programada
```

## 7. Fuera de alcance

- Crear o programar entregas desde la aplicación del empleado.
- Modificar el proveedor, los productos o las cantidades esperadas de una entrega programada.
- Administrar proveedores o generar órdenes de compra.
- Definir un proceso de reclamación al proveedor por diferencias en la entrega.
- Definir automáticamente ajustes de inventario por diferencias entre cantidades esperadas y recibidas.
- Definir aprobaciones adicionales de un administrador.
- Definir el mecanismo técnico de bloqueo concurrente del canal de admisión.

## 8. Preguntas abiertas

- **Verificación de identidad:** la pantalla actual muestra el empleado de la sesión con nombre y correo, y solicita confirmar el correo. La regla descrita requiere verificar nickname y luego solicitar correo y contraseña. ¿El nickname se confirma automáticamente desde la sesión o debe ingresarse nuevamente?
- **Confirmación de correo:** ¿el correo solicitado debe coincidir exactamente con el correo asociado al empleado autenticado?
- **Productos recibidos:** la captura muestra una lista de productos con casillas de selección. ¿Estas casillas indican qué productos fueron efectivamente recibidos o solamente cuáles hacen parte de la entrega?
- **Diferencias de cantidades:** ¿el empleado puede modificar la cantidad recibida cuando no coincide con la cantidad esperada? ¿Qué sucede si falta o sobra mercancía?
- **Observaciones:** ¿las observaciones son opcionales y pueden ser editadas por el empleado durante la admisión?
- **Horario:** ¿se permite iniciar la admisión antes de la hora programada, después de ella o en cualquier momento mientras la entrega esté pendiente?
- **Liberación del turno:** ¿el empleado puede liberar la admisión en cualquier momento antes de completarla? ¿Debe conservarse un registro de quién la tuvo asignada anteriormente?
- **Canal único:** ¿la restricción de una sola admisión simultánea aplica a toda la tienda o a cada dispositivo/empleado? La descripción actual indica que solo un empleado de la tienda puede realizar admisiones al tiempo.
- **Estado persistente:** ¿la entrega debe mostrar un estado específico cuando otro empleado ya la tiene asignada?
- **Actualización del inventario:** ¿completar la admisión debe aumentar automáticamente las existencias de los productos o solamente registrar que la entrega fue recibida? Esta relación no está definida todavía en el modelo conceptual.

## 9. Dependencias y trazabilidad

- **Pantalla existente:** Admisión de Mercancía.
- **Lista observada:** entregas programadas con código (por ejemplo, `REC-501`), proveedor, fecha y hora, productos, cantidades, observaciones y estado pendiente.
- **Formulario observado:** detalle de la entrega, productos esperados, empleado receptor asignado automáticamente, confirmación de correo y contraseña, observaciones y acciones para cancelar/liberar turno o completar admisión.
- **Cambio o verificación requerida:** contrastar el flujo actual de confirmación de correo con la regla de verificar nickname y solicitar correo y contraseña.
- **Restricción importante:** el canal de admisión debe impedir que dos empleados reciban entregas simultáneamente.
- **Modelo:** `RecepcionMercancia`, `Tienda`, `Empleado` y `Producto`. La relación detallada entre una recepción y sus productos no está especificada en el modelo conceptual actual.
- **Documentación general:** `docs/prd.md`, `docs/requisitos.md`, `docs/architectural_spine.md`, `docs/modelo.md`.

## 10. Historial

| Versión | Fecha | Autor | Cambio | Estado |
|---|---|---|---|---|
| 0.1.0 | 26/11/2026 | Santiago Cabal | Creación inicial de la especificación para consultar, asumir, liberar y completar la recepción de entregas programadas. | Borrador |
