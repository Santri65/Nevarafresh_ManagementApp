# F-01 · Modificar inventario

> **Versión:** 0.1.0  
> **Estado:** borrador  
> **Creador inicial:** Santiago Cabal  
> **Fecha de creación:** 26/11/2026  
> **Última actualización:** 26/11/2026  
> **Requisitos relacionados:** RQF-01, RQF-02  
> **Modelo relacionado:** Tienda, Producto, Inventario, Empleado, MovimientoInventario

## 1. Objetivo

Permitir que un empleado de una tienda ajuste la existencia de un producto del inventario, agregando o retirando una cantidad determinada. Antes de aplicar el cambio, la aplicación debe verificar la identidad del empleado mediante sus credenciales.

## 2. Actores

- **Empleado:** consulta un producto y solicita aumentar o disminuir su existencia. Debe confirmar su identidad antes de completar la operación.
- **Inventario:** información de existencias de los productos de la tienda, presentada en la pantalla de Inventario.

## 3. Flujo principal

1. El empleado accede a la pantalla de Inventario de su tienda.
2. Selecciona un producto para consultar su detalle.
3. Desde el detalle del producto, el empleado indica si desea agregar o retirar unidades y especifica la cantidad correspondiente.
4. La aplicación presenta una pantalla o sección de verificación de seguridad.
5. El empleado ingresa su nickname y contraseña para confirmar que es un empleado autorizado de la tienda.
6. Si la verificación es correcta y el ajuste cumple las reglas de inventario, la aplicación aplica el cambio.
7. La información del producto se actualiza para reflejar la nueva existencia.

## 4. Reglas de negocio

- El ajuste debe corresponder a un producto del inventario de la tienda en la que opera el empleado.
- El empleado puede solicitar agregar o retirar una cantidad del inventario.
- La cantidad que se retire no puede provocar que la existencia resultante sea menor que cero.
- La verificación de identidad utiliza el **nickname y la contraseña** del empleado.
- El correo electrónico no se utiliza como identificador para esta verificación.
- Las credenciales corresponden al empleado que inició sesión previamente en la aplicación; aun así, debe realizarse la confirmación solicitada antes de completar el ajuste.
- El cambio solo se aplica cuando la verificación es correcta y la cantidad solicitada es válida.
- Si la verificación falla o el ajuste no es válido, las existencias deben permanecer sin cambios.

## 5. Estados y transiciones

La operación de ajuste contempla los siguientes resultados observables:

- **Pendiente de confirmación:** el empleado ha indicado el tipo y la cantidad del ajuste, pero todavía no ha completado la verificación.
- **Completado:** la verificación fue correcta y el inventario refleja el ajuste.
- **No completado:** la verificación falló o la cantidad solicitada no cumple las reglas; el inventario conserva su valor anterior.

Estos estados describen el proceso de ajuste. No implican que deban crearse estados persistentes adicionales en el modelo de datos.

## 6. Criterios de aceptación

```gherkin
# language: es

Característica: Modificar inventario

  Escenario: Agregar unidades a un producto
    Dado que el empleado consulta un producto de su tienda
    Y el producto tiene una existencia registrada
    Cuando selecciona la opción de agregar
    Y especifica una cantidad válida
    Y confirma su identidad con nickname y contraseña correctos
    Entonces la existencia del producto aumenta en la cantidad indicada

  Escenario: Retirar unidades sin dejar existencia negativa
    Dado que el empleado consulta un producto con existencia suficiente
    Cuando selecciona la opción de retirar
    Y especifica una cantidad que no supera la existencia disponible
    Y confirma su identidad con nickname y contraseña correctos
    Entonces la existencia del producto disminuye en la cantidad indicada

  Escenario: Impedir una existencia negativa
    Dado que el empleado consulta un producto con una existencia determinada
    Cuando intenta retirar una cantidad superior a esa existencia
    Entonces la aplicación impide completar el ajuste
    Y la existencia del producto permanece sin cambios

  Escenario: Rechazar credenciales incorrectas
    Dado que el empleado ha indicado un ajuste válido
    Cuando ingresa un nickname o una contraseña incorrectos
    Entonces la aplicación no completa el ajuste
    Y la existencia del producto permanece sin cambios

  Escenario: No utilizar el correo para confirmar la identidad
    Dado que el empleado debe confirmar un ajuste de inventario
    Cuando se presenta la verificación de seguridad
    Entonces se solicita el nickname y la contraseña del empleado
    Y no se utiliza el correo electrónico como identificador de esta verificación

  Escenario: Actualizar la información después de un ajuste exitoso
    Dado que el empleado completa correctamente un ajuste
    Cuando regresa a la información del producto
    Entonces se muestra la existencia actualizada
```

## 7. Fuera de alcance

- Crear productos nuevos o eliminar productos del catálogo.
- Definir permisos diferenciados por perfil de empleado.
- Establecer aprobaciones de un supervisor o administrador.
- Definir reglas de abastecimiento o reposición automática.
- Definir cómo se distribuye un ajuste entre bodega y exhibición.
- Definir el detalle técnico de persistencia o sincronización de los cambios.

## 8. Preguntas abiertas

- **Distribución de existencias:** la interfaz actual muestra cantidades separadas para “Disponible”, “En Bodega” y “En Exhibición”. ¿El ajuste solicitado modifica únicamente la existencia disponible o el empleado debe indicar también si agrega o retira unidades de bodega o exhibición?
- **Tipo de movimiento:** ¿agregar y retirar son los únicos tipos de ajuste, o deben distinguirse motivos como recepción, merma, corrección o venta?
- **Cantidad:** ¿se permiten cantidades decimales para productos medidos en kg? La interfaz muestra productos con unidades distintas.
- **Detalle del producto:** ¿el ajuste se realiza desde una vista de detalle dedicada o se reemplazan los botones actuales de incremento y decremento directamente en la tarjeta?
- **Registro del movimiento:** el modelo contempla `MovimientoInventario`, pero falta definir qué información debe conservar cada movimiento y si todo ajuste debe generar uno.

## 9. Dependencias y trazabilidad

- **Pantalla existente:** Inventario de Tienda, con búsqueda, filtros por categoría y tarjetas de producto.
- **Comportamiento actual observado:** las tarjetas muestran código de barras, categoría y cantidades de disponible, bodega y exhibición; también presentan acciones `Vender -1` y `Agregar +1`.
- **Cambio requerido:** sustituir o complementar esas acciones con el flujo de ajuste por cantidad y verificación mediante nickname y contraseña.
- **Modelo:** `Tienda`, `Producto`, `Inventario`, `Empleado` y potencialmente `MovimientoInventario`.
- **Documentación general:** `docs/prd.md`, `docs/requisitos.md`, `docs/architectural_spine.md`, `docs/modelo.md`.

## 10. Historial

| Versión | Fecha | Autor | Cambio | Estado |
|---|---|---|---|---|
| 0.1.0 | 26/11/2026 | Santiago Cabal | Creación inicial de la especificación para modificar existencias mediante cantidad y verificación del empleado. | Borrador |
