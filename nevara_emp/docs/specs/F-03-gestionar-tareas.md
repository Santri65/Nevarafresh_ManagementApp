# F-03 · Gestionar tareas

> **Versión:** 0.1.0  
> **Estado:** borrador  
> **Creador inicial:** Santiago Cabal  
> **Fecha de creación:** 26/11/2026  
> **Última actualización:** 26/11/2026  
> **Requisitos relacionados:** RQF-07  
> **Modelo relacionado:** Tienda, Empleado, Tarea

## 1. Objetivo

Permitir que cada empleado consulte las tareas que tiene asignadas para la jornada y actualice el estado de su avance durante el día.

Las tareas pueden corresponder a actividades operativas recurrentes de la tienda, como revisar productos, o a actividades asignadas por un superior. El empleado utiliza esta pantalla para dar seguimiento a las tareas y marcar su progreso; no es responsable de crear nuevas tareas.

## 2. Actores

- **Empleado:** consulta las tareas que tiene asignadas y actualiza el estado de cada una.
- **Tareas:** elementos de trabajo asociados a la operación de la tienda y al empleado responsable.

La asignación inicial de tareas por parte de un superior se contempla como parte del contexto del producto, pero la creación y asignación administrativa de tareas no forma parte de las acciones disponibles para el empleado en esta funcionalidad.

## 3. Flujo principal

1. El empleado ingresa a la pantalla de Tareas.
2. La aplicación presenta en una lista las tareas que tiene asignadas para la jornada.
3. Cada tarea muestra su descripción, nivel de atención y estado actual.
4. El empleado puede consultar la lista y utilizar los filtros disponibles para encontrar tareas según su estado.
5. Junto al nivel de atención o en el control correspondiente de la tarjeta, el empleado dispone de una acción para cambiar el estado de la tarea.
6. El empleado puede cambiar el estado entre:
   - **Faltante**
   - **En proceso**
   - **Completada**
7. Cuando una tarea se marca como completada, la interfaz la muestra visualmente como terminada, con el texto tachado o un tratamiento visual equivalente.
8. La aplicación registra la fecha en que se completó la tarea y la presenta como fecha de terminación.
9. Al iniciar una nueva jornada, las tareas diarias recurrentes vuelven a estar disponibles para su cumplimiento.

## 4. Reglas de negocio

- El empleado consulta y modifica el estado de las tareas que tiene asignadas.
- El empleado no puede crear tareas nuevas desde esta pantalla.
- La creación y asignación de tareas corresponde a una fuente externa al flujo del empleado, como la configuración de tareas recurrentes o la asignación de un superior.
- Cada tarea tiene un nivel de atención definido al momento de su creación:
  - Alta.
  - Media.
  - Baja.
- El nivel de atención es informativo para que el empleado pueda reconocer la importancia relativa de las tareas.
- Los estados disponibles para el seguimiento de una tarea son:
  - Faltante.
  - En proceso.
  - Completada.
- El empleado puede actualizar el estado de una tarea mediante el control asociado a ella.
- Las tareas que no estén completadas muestran su fecha de asignación.
- Cuando una tarea se completa, la fecha mostrada debe corresponder a la fecha en que fue terminada, en lugar de mostrar la fecha de asignación como fecha principal.
- Las tareas diarias recurrentes deben reiniciar su estado para una nueva jornada, de modo que puedan volver a cumplirse. El reinicio no debe interpretarse como la creación de una tarea duplicada.
- La presentación de una tarea completada debe distinguirla visualmente de las tareas pendientes o en proceso.

## 5. Estados y transiciones

Estados visibles para el empleado:

| Estado | Significado |
|---|---|
| Faltante | La tarea está asignada, pero todavía no se ha comenzado o completado. |
| En proceso | El empleado ha comenzado a realizar la tarea. |
| Completada | El empleado indica que terminó la tarea. |

El empleado puede actualizar el estado mediante el control de la tarjeta. La especificación no establece restricciones adicionales sobre qué transiciones están permitidas entre estos estados.

### Reinicio diario

Las tareas recurrentes de la jornada deben volver a un estado que permita su cumplimiento al comenzar un nuevo día. La fecha de asignación y la fecha de terminación deben reflejar el ciclo de la jornada correspondiente.

La regla exacta de reinicio —por ejemplo, hora de corte, zona horaria y tratamiento de tareas no recurrentes— queda pendiente de definición.

## 6. Criterios de aceptación

```gherkin
# language: es

Característica: Gestionar tareas

  Escenario: Consultar las tareas asignadas
    Dado que el empleado tiene tareas asignadas para la jornada
    Cuando ingresa a la pantalla de Tareas
    Entonces la aplicación muestra sus tareas en una lista
    Y cada tarea presenta su nivel de atención y estado

  Escenario: Cambiar una tarea a en proceso
    Dado que el empleado consulta una tarea en estado Faltante
    Cuando cambia su estado a En proceso
    Entonces la tarea se muestra con el estado En proceso

  Escenario: Completar una tarea
    Dado que el empleado consulta una tarea asignada
    Cuando cambia su estado a Completada
    Entonces la tarea se muestra como terminada
    Y se registra la fecha en que fue completada

  Escenario: Mostrar la fecha de asignación de una tarea no completada
    Dado que el empleado consulta una tarea en estado Faltante o En proceso
    Cuando visualiza la información de la tarea
    Entonces se muestra su fecha de asignación

  Escenario: Mostrar la fecha de terminación
    Dado que el empleado consulta una tarea en estado Completada
    Cuando visualiza la información de la tarea
    Entonces se muestra la fecha en que fue completada

  Escenario: Filtrar tareas por estado
    Dado que el empleado tiene tareas en diferentes estados
    Cuando selecciona un filtro de estado
    Entonces la lista muestra las tareas que corresponden al estado seleccionado

  Escenario: No permitir crear tareas desde la pantalla del empleado
    Dado que el empleado se encuentra en la pantalla de Tareas
    Cuando consulta las acciones disponibles
    Entonces no se presenta una opción para crear una nueva tarea

  Escenario: Reiniciar tareas recurrentes para una nueva jornada
    Dado que una tarea recurrente fue completada en la jornada anterior
    Cuando comienza una nueva jornada
    Entonces la tarea vuelve a estar disponible para su cumplimiento
    Y no se crea una tarea duplicada
```

## 7. Fuera de alcance

- Crear tareas nuevas desde la pantalla del empleado.
- Definir un formulario para que el empleado asigne tareas a otros empleados.
- Implementar la administración de tareas por parte de un superior.
- Definir reglas de aprobación o validación de tareas completadas.
- Definir notificaciones o recordatorios automáticos.
- Definir métricas de productividad o evaluación del empleado.
- Definir el mecanismo técnico de recurrencia o programación de tareas.

## 8. Preguntas abiertas

- **Reinicio diario:** ¿todas las tareas se reinician cada día o solamente las tareas recurrentes? ¿A qué hora se realiza el reinicio?
- **Tareas asignadas por superiores:** ¿el superior o administrador existe como usuario y módulo dentro del alcance actual, o las tareas se cargarán previamente desde otra fuente?
- **Filtro por prioridad:** la descripción menciona filtrar por nivel de atención, pero la captura muestra filtros por estado (`Todas`, `Faltantes`, `En proceso`, `Terminadas`). ¿Se requiere conservar el filtro por estado y agregar otro por prioridad, o reemplazarlo?
- **Cambio de estado:** ¿se permite pasar directamente de Faltante a Completada, o debe pasar primero por En proceso?
- **Fecha de asignación:** cuando una tarea recurrente se reinicia, ¿la fecha de asignación se actualiza a la nueva jornada?
- **Tareas no recurrentes:** ¿qué ocurre con una tarea asignada por un superior que no se completó durante el día?
- **Visibilidad:** ¿cada empleado ve exclusivamente sus tareas o también puede consultar tareas de otros empleados de la tienda?

## 9. Dependencias y trazabilidad

- **Pantalla existente:** Tareas.
- **Elementos observados:** panel de filtros, tarjetas de tareas, nivel de atención, selector de estado y fecha de asignación o terminación.
- **Cambio requerido:** retirar la acción `Nueva Tarea` de la vista del empleado y mantener las acciones enfocadas en consultar y actualizar el estado de las tareas asignadas.
- **Filtros observados:** Todas, Faltantes, En proceso y Terminadas.
- **Niveles de atención observados:** Alta, Media y Baja.
- **Modelo:** `Tarea`, `Empleado` y `Tienda`.
- **Documentación general:** `docs/prd.md`, `docs/requisitos.md`, `docs/architectural_spine.md`, `docs/modelo.md`.

## 10. Historial

| Versión | Fecha | Autor | Cambio | Estado |
|---|---|---|---|---|
| 0.1.0 | 26/11/2026 | Santiago Cabal | Creación inicial de la especificación para consultar tareas asignadas y actualizar su estado. | Borrador |
