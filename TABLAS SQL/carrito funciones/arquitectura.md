# Arquitectura del carrito de venta

Estado: **en construccion**. Se crea y se prueba una funcion a la vez.
Esquema de funciones: `pos`. Las reglas viven en `Validaciones Venta/reglas generales de venta.sql`.
Las funciones del carrito viven en `carrito funciones/carrito_funciones.sql`.

## 1. Regla de cantidad (2 x 1 por linea)

Una linea con cantidad N descuenta `floor(N / 2) x valor_unitario`.

| Cantidad | Gratis | Se paga |
|---|---|---|
| 1 | 0 | 1 |
| 2 | 1 | 1 |
| 3 | 1 | 2 |
| 4 | 2 | 2 |
| 5 | 2 | 3 |
| 6 | 3 | 3 |

Solo aplica si el tamano de la linea tiene `is_aplica_precio_aplica_2_x_1 = true`
(45 Mediana, 46 Grande, 47 ExtraGrande, 48 Familiar). En otros productos el descuento queda en 0.

Tampoco aplica si el tipo de pedido de la venta tiene `eccs_tipo_pedido.is_aplica_2_x_1 = false`
(Uber, Didi y app movil). Lo revisa `fn_tipo_pedido_aplica_2_x_1` al inicio de `validar` y de `por_cantidad_aplicar`.

Convivencia con el 2 x 1 por pareja:
- Lineas con cantidad 1: se emparejan entre si (`validar` / `aplicar` / `revertir`, con `id_pareja_2_x_1`).
- Lineas con cantidad 2 o mas: se descuentan a si mismas (`por_cantidad`), sin pareja.
- Limitacion conocida: la unidad que sobra en una cantidad impar no se empareja con otras lineas.

## 2. Mapa de funciones

```
CARRITO (carrito_funciones.sql)
├── pos.fn_eliminar_producto_comprobante_ventas_info        boton eliminar   [listo, probado]
├── pos.fn_carrito_cambiar_cantidad                          + y - (lo llama el backend)  [listo, probado]
│   ├── pos.fn_carrito_aumentar_cantidad                     boton +          [listo, probado]
│   └── pos.fn_carrito_disminuir_cantidad                    boton -          [listo, probado]
└── (backend) POST /pos/carrito/cantidad  ->  modules/pos/carrito  ->  pos.fn_carrito_cambiar_cantidad
    (front) preventa.service.ts: getIncrementaCarrito / getDisminuyeCarrito

ORQUESTADORES (reglas generales de venta.sql)
├── fn_aplicar_validaciones_venta_info          agregar linea (cantidad 1)   [listo]
├── fn_revertir_validaciones_venta_info         eliminar / cambiar cantidad  [listo]
└── fn_aplicar_validaciones_cantidad_venta_info              linea con cantidad cambiada [listo, probado]

REGLA 01 - 2 x 1
├── fn_regla_01_2_x_1_validar / _aplicar / _revertir   por pareja   [listo]
├── fn_regla_01_2_x_1_descuento_por_cantidad           (calculo puro)  [listo, probado]
└── fn_regla_01_2_x_1_por_cantidad_aplicar             [listo, probado]

HELPER
└── fn_resolver_tamano_precio                           [listo]
```

## 3. Flujo del boton + (aumentar)

```
A  App: + sobre una linea (nueva cantidad N)
   └─> pos.fn_carrito_aumentar_cantidad(sucursal, linea, N)
         1. valida sucursal, linea activa y N mayor a la cantidad actual
         2. UPDATE cantidad = N          (con N >= 2 la linea deja de ser candidata a pareja)
         3. fn_revertir_validaciones_venta_info
              - limpia la linea (marcas y descuento anteriores)
              - si estaba emparejada, libera a la pareja y la vuelve a emparejar con otra
         4. fn_aplicar_validaciones_cantidad_venta_info
              └─> fn_regla_01_2_x_1_por_cantidad_aplicar
                    └─> fn_regla_01_2_x_1_descuento_por_cantidad
B  Respuesta: { success, cantidad, descuento, validaciones }
```

## 4. Pendientes

- Probar los botones + y - desde la app (preventa) y revisar el caso de cantidad 0 en el front.
- Borrar el endpoint viejo `/controlventas/comprobante/item/cantidad` (`ComprobanteVentaQuery.itemAumenta`) y `getItemCantidad` del front.
- Definir si la cantidad debe reflejarse en `eccs_venta_produccion.cantidad`.
- Regla 02: refresco gratis (validar / aplicar / revertir) y su conexion al orquestador y al carrito.
- Borrar `fn_validacion_01_promocion_2_x_1` y `controlventas.fn_item_aumenta` cuando nada los llame.
- Decidir el destino de `fn_agregar_eccs_productos_pizzas_venta`.
