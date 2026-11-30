# F-02 · Registrar vencimientos y mermas

> **Versión:** 0.1.0  
> **Estado:** borrador  
> **Creador inicial:** Santiago Cabal  
> **Fecha de creación:** 26/11/2026  
> **Última actualización:** 26/11/2026  
> **Requisitos relacionados:** RQF-05, RQF-08  
> **Modelo relacionado:** Tienda, Inventario, Producto, Empleado, Novedad

## 1. Objetivo

Permitir que un empleado registre un reporte relacionado con un producto que presenta vencimiento, caducidad o algún problema que afecte su estado. El registro debe identificar el tipo de novedad, el producto involucrado y la cantidad afectada, y debe quedar disponible en la pantalla de Reportes y Novedades.

La pantalla contempla también tipos de novedad relacionados con fallas de equipos de la tienda. El alcance y los datos específicos de ese tipo de reporte deben terminar de definirse.

## 2. Actores

- **Empleado:** identifica la novedad, registra la información solicitada y confirma su identidad antes de completar el reporte.
- **Pantalla de Reportes y Novedades:** permite crear reportes y consultar los reportes registrados mediante una lista y filtros de estado.

No se considera un administrador como actor operativo implementado en el alcance actual del proyecto.

## 3. Flujo principal

1. El empleado ingresa a la pantalla de Reportes y Novedades.
2. Selecciona la opción **Hacer Reporte**.
3. La aplicación presenta el formulario para registrar una novedad.
4. El empleado selecciona el tipo de novedad. Entre los tipos contemplados se encuentran:
   - Vencimiento o caducidad de un producto.
   - Problema relacionado con un producto.
   - Falla de un equipo de la tienda.
5. Cuando el reporte está relacionado con un producto, el empleado selecciona el producto involucrado.
6. El empleado puede escribir una descripción de la situación. Este campo es opcional.
7. El empleado especifica la cantidad afectada.
8. La aplicación presenta la verificación de seguridad.
9. El empleado ingresa su nickname y contraseña para confirmar su identidad.
10. Si la verificación es correcta y la información requerida es válida, la aplicación registra el reporte.
11. El reporte aparece en la lista de Reportes y Novedades, junto con una identificación del empleado que lo registró.
12. El empleado puede consultar los reportes registrados y utilizar los filtros disponibles por estado.

## 4. Reglas de negocio

- Cada reporte debe tener un tipo de novedad seleccionado.
- Para un reporte relacionado con un producto, debe identificarse el producto involucrado.
- La descripción de la situación es opcional.
- La cantidad afectada debe ser especificada para los reportes de productos.
- Antes de completar el reporte, se debe verificar la identidad del empleado mediante nickname y contraseña.
- El correo electrónico no debe utilizarse como identificador de esta verificación.
- El reporte debe mostrar quién fue el empleado que lo registró. En la lista, esta información se presenta como un texto secundario debajo del reporte.
- En el alcance actual no se implementa un administrador que gestione los reportes.
- Por tanto, el empleado puede crear reportes y retirar reportes de la lista según el comportamiento definido para esta versión; no debe implementarse una gestión administrativa de estados sin una decisión posterior.
- La interfaz existente contempla los estados **Pendiente**, **En revisión** y **Resuelto**, asociados en el diseño actual a una clasificación administrativa. La asignación y modificación de esos estados queda pendiente de definición porque no existe un administrador dentro del alcance actual.
- No debe asumirse que el empleado puede marcar un reporte como resuelto o cambiarlo a revisión.

## 5. Estados y transiciones

La interfaz observada presenta filtros para:

- Todos.
- Pendiente.
- En revisión.
- Resuelto.

Las tarjetas de reporte muestran uno de esos estados. Sin embargo, el proceso que asigna o cambia dichos estados no está definido para el alcance actual, dado que la gestión administrativa no forma parte del proyecto.

Por ahora, se documentan como estados visibles en la interfaz existente, no como transiciones que el empleado pueda ejecutar. Debe definirse qué estado recibe un reporte recién creado y cómo se comporta la eliminación de un reporte.

## 6. Criterios de aceptación

```gherkin
# language: es

Característica: Registrar vencimientos y mermas

  Escenario: Abrir el formulario de reporte
    Dado que el empleado se encuentra en la pantalla de Reportes y Novedades
    Cuando selecciona la opción "Hacer Reporte"
    Entonces la aplicación presenta el formulario para registrar una novedad

  Escenario: Seleccionar el tipo de novedad
    Dado que el empleado está creando un reporte
    Cuando consulta las opciones de tipo de novedad
    Entonces puede identificar las opciones disponibles para vencimiento o caducidad,
    problemas de productos y fallas de equipos

  Escenario: Registrar una novedad relacionada con un producto
    Dado que el empleado está creando un reporte de producto
    Cuando selecciona el producto involucrado
    Y especifica la cantidad afectada
    Y completa correctamente la verificación con nickname y contraseña
    Entonces la aplicación registra el reporte asociado al producto seleccionado

  Escenario: Registrar un reporte con descripción opcional
    Dado que el empleado está creando un reporte
    Y ha seleccionado el tipo de novedad y completado los datos requeridos
    Cuando deja vacía la descripción de la situación
    Y completa correctamente la verificación de identidad
    Entonces la aplicación permite registrar el reporte sin descripción

  Escenario: Rechazar una verificación de identidad incorrecta
    Dado que el empleado ha completado la información del reporte
    Cuando ingresa un nickname o una contraseña incorrectos
    Entonces la aplicación no registra el reporte

  Escenario: Mostrar quién registró el reporte
    Dado que existe un reporte registrado
    Cuando el empleado consulta la lista de reportes
    Entonces se muestra debajo del reporte una identificación del empleado que lo registró

  Escenario: Consultar los reportes por estado
    Dado que existen reportes con diferentes estados
    Cuando el empleado selecciona uno de los filtros de estado
    Entonces la lista muestra los reportes correspondientes al filtro seleccionado

  Escenario: No permitir gestión administrativa de estados al empleado
    Dado que el empleado consulta un reporte
    Cuando visualiza su estado
    Entonces no se le presenta una acción para cambiarlo a pendiente,
    en revisión o resuelto
```

## 7. Fuera de alcance

- Implementar un administrador o panel administrativo.
- Asignar reportes a administradores.
- Implementar aprobación, revisión o resolución administrativa.
- Permitir que el empleado cambie manualmente el estado del reporte.
- Definir un flujo de mantenimiento o reparación para equipos.
- Definir acciones automáticas sobre el inventario al registrar un vencimiento o merma.
- Definir notificaciones a otros empleados o responsables.

## 8. Preguntas abiertas

- **Estados:** si no existe administrador en este proyecto, ¿los reportes nuevos deben permanecer siempre en un único estado o se conservarán los estados visuales actuales solo como información de demostración?
- **Eliminación:** ¿el empleado puede eliminar cualquier reporte que aparezca en la lista o solamente los que él mismo creó? ¿Se requiere confirmación antes de eliminar?
- **Tipos de novedad:** ¿“Vencimiento” y “producto caducado” son un mismo tipo, o deben ser opciones separadas?
- **Fallas de equipos:** ¿qué información debe solicitarse cuando el reporte corresponde a un equipo y no a un producto? En ese caso, no se debe exigir seleccionar un producto ni especificar una cantidad de producto sin una decisión explícita.
- **Cantidad afectada:** ¿se permiten cantidades decimales y cómo se representa la unidad (unidades, kg u otra)?
- **Estado inicial:** ¿qué estado se asigna a un reporte recién creado mientras no exista gestión administrativa?
- **Identificación del empleado:** ¿la lista debe mostrar el nickname, nombre completo u otro dato visible? El modelo actual solo identifica la entidad `Empleado`, no sus atributos.

## 9. Dependencias y trazabilidad

- **Pantalla existente:** Reportes y Novedades.
- **Formulario observado:** selector de tipo de novedad, campo de descripción, campo de cantidad afectada y sección de autorización.
- **Diferencia que debe corregirse:** la captura muestra correo electrónico y contraseña; la regla definida para esta funcionalidad requiere nickname y contraseña.
- **Lista observada:** filtros Todos, Pendiente, En revisión y Resuelto; tarjetas con identificador, descripción, estado, autor y fecha/hora.
- **Modelo:** `Novedad`, `Empleado`, `Inventario`, `Producto` y `Tienda`.
- **Documentación general:** `docs/prd.md`, `docs/requisitos.md`, `docs/architectural_spine.md`, `docs/modelo.md`.

## 10. Historial

| Versión | Fecha | Autor | Cambio | Estado |
|---|---|---|---|---|
| 0.1.0 | 26/11/2026 | Santiago Cabal | Creación inicial de la especificación para registrar novedades de productos y reportes operativos. | Borrador |
