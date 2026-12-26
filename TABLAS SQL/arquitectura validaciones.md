# Arquitectura de validaciones de venta

Estado: **diseño propuesto**. Las funciones marcadas con (nueva) todavia no existen en la base.
Esquema de funciones: `pos`. Tablas: `public`.

## 1. Mapa de funciones

```
POS / schema "pos"
│
├── PUNTOS DE ENTRADA (A)  <- lo que llama el backend Java
│   ├── fn_get_selector_especialidades            <- especialidad (/selector/especialidades)
│   └── fn_insertar_en_comprobante_venta_info     <- pizza armada, producto 207
│
├── TRIGGER (se dispara solo en cada INSERT)
│   └── trg_clasificar_venta_info (BEFORE INSERT en eccs_comprobante_venta_info)
│       └── fn_trg_clasificar_venta_info
│           ├── fn_clasificar_is_especialidad
│           ├── fn_clasificar_is_promocion
│           └── fn_clasificar_is_armado_pizza
│
├── ORQUESTADOR (un solo camino para todas las reglas)
│   ├── fn_aplicar_validaciones_venta_info        <- lo llaman los dos puntos de entrada
│   │   ├── pg_advisory_xact_lock(id_venta)       (nueva) evita carreras en la misma venta
│   │   ├── regla 01  2 x 1
│   │   └── regla 02  refresco gratis
│   └── fn_revertir_validaciones_venta_info (nueva) <- lo llama cancelar / eliminar linea (B)
│
├── REGLAS (cada una: validar -> aplicar -> revertir)
│   ├── 01 2 x 1
│   │   ├── fn_regla_01_2_x_1_validar    (nueva) solo lee: devuelve id de la pareja o null
│   │   ├── fn_regla_01_2_x_1_aplicar    (nueva) marca ambas lineas, id_pareja_2_x_1, descuento
│   │   └── fn_regla_01_2_x_1_revertir   (nueva) limpia a la otra y la deja disponible
│   └── 02 refresco gratis (pendiente)
│       ├── fn_regla_02_refresco_gratis_validar
│       ├── fn_regla_02_refresco_gratis_aplicar   (id_origen_refresco_gratis)
│       └── fn_regla_02_refresco_gratis_revertir
│
└── HELPERS COMPARTIDOS (reglas generales de venta.sql)
    └── fn_resolver_tamano_precio(id_precio, id_sucursal)   (nueva) coalesce(id_eccs_tamano_pizza, id)
```

Hoy `fn_validacion_01_promocion_2_x_1` mezcla validar y aplicar en una sola funcion. Las funciones
`fn_regla_01_*` la reemplazan.

## 2. Camino de una pizza (A -> B)

```
A  App agrega pizza
   │
   ├─ especialidad ──> fn_get_selector_especialidades
   │                     1. valida entrada, venta, especialidad, precio
   │                     2. INSERT eccs_venta_produccion (cabecera)
   │                     3. INSERT eccs_comprobante_venta_info ──> trg_clasificar_venta_info
   │                     │                                        (is_especialidad / is_promocion / is_armado_pizza)
   │                     4. UPDATE cabecera con id de la linea
   │                     5. INSERT eccs_venta_produccion_detalle (receta)
   │                     6. ──────────────┐
   │                                      v
   └─ pizza armada ──> fn_insertar_en_comprobante_venta_info
                         (mismo flujo; calcula precio de eccs_orden_produccion,
                          producto 207) ───────────────┐
                                                       v
                         fn_aplicar_validaciones_venta_info(sucursal, venta, id_linea, id_precio)
                           │
                           ├─ lock por venta
                           ├─ regla 01: validar
                           │     ├─ el tamano aplica 2 x 1?  (fn_resolver_tamano_precio + bandera)
                           │     ├─ el tipo de pedido permite 2 x 1? (fn_tipo_pedido_aplica_2_x_1; Uber/Didi/app no)
                           │     └─ hay linea disponible del mismo tamano?
                           │            no -> queda esperando (sin cambios)
                           │            si -> regla 01: aplicar
                           │                    - is_prmocion_2_x_1 = true en las dos
                           │                    - id_pareja_2_x_1 cruzado
                           │                    - descuento = valor_unitario en la mas barata
                           ├─ regla 02: validar -> aplicar (refresco gratis)
                           └─ devuelve JSON { regla, aplico, id_pareja, descuento }
                                     │
B  Respuesta al backend  <───────────┘
   { success, id_venta_info, descuento, validaciones }
```

## 3. Camino de cancelacion

```
A  Se cancela o elimina una linea
   └─> (funcion actual de eliminar, por revisar)
         └─> fn_revertir_validaciones_venta_info(linea)
               ├─ regla 01 revertir: limpia a la pareja, la vuelve a emparejar si hay otra esperando
               └─ regla 02 revertir: libera el refresco
B  Venta recalculada
```

## 4. Columnas de eccs_comprobante_venta_info que usan las reglas

| Columna | Uso |
|---|---|
| `is_prmocion_2_x_1` | La linea ya esta cubierta por un 2 x 1. Impide el 3 x 1. |
| `id_pareja_2_x_1` (nueva) | Linea con la que formo pareja. Se llena en las dos filas. |
| `id_origen_refresco_gratis` (nueva) | En la linea del refresco: pizza que lo origino. |
| `descuento` | `valor_unitario` en la linea mas barata de la pareja; 0 en la otra. |
| `cantidad` | El flujo nuevo siempre inserta 1. |
| `is_especialidad`, `is_armado_pizza`, `is_promocion` | Los llena el trigger al insertar. |

Banderas en `eccs_producto_servicio_precios` (solo en las filas de tamano):
`is_aplica_precio_aplica_2_x_1` (45 Mediana, 46 Grande, 47 ExtraGrande, 48 Familiar)
e `is_aplica_refresco_gratis` (237 Personal). Las filas de cada especialidad apuntan a su tamano
con `id_eccs_tamano_pizza`.

## 5. Escenarios del 2 x 1 (mismo tamano)

| # | Situacion | Resultado |
|---|---|---|
| 1 | Una pizza, cantidad 1 | Espera pareja: `prom = false`, pareja nula, descuento 0. |
| 2 | Segunda pizza, otra fila | Las dos con `prom = true` y `id_pareja_2_x_1` cruzado. La mas barata lleva el descuento. |
| 3 | Tercera pizza | Espera pareja. No hay 3 x 1. |
| 4 | Cuarta pizza | Se empareja con la tercera. |
| 5 | Tamanos distintos | No se emparejan. |
| 6 | Especialidad con pizza armada del mismo tamano | Si se emparejan. |
| 7 | Tamano sin bandera (49, 50, 237) | No aplica 2 x 1. |
| 8 | Se cancela una pizza emparejada | `revertir` limpia a la otra y la deja disponible. |
| 9 | Linea con cantidad 2 | Solo la crea la funcion vieja. Queda por decidir. |

## 6. Pendientes

- Crear las columnas `id_pareja_2_x_1` e `id_origen_refresco_gratis` (script de ALTER).
- Partir `fn_validacion_01_promocion_2_x_1` en validar / aplicar / revertir.
- Crear `fn_revertir_validaciones_venta_info` y enlazarla al flujo de eliminar o cancelar linea.
- Plataforma: resuelto. Uber, Didi y la app movil no llevan 2 x 1 (`eccs_tipo_pedido.is_aplica_2_x_1 = false`,
  helper `fn_tipo_pedido_aplica_2_x_1`). Al cambiar el tipo de venta, `pos.fn_update_tipo_venta` llama a
  `fn_recalcular_validaciones_venta` y el 2 x 1 se quita o se reaplica en toda la venta [probado].
- Decidir el destino de `fn_agregar_eccs_productos_pizzas_venta` (la usan `preventa.ts:304` y
  `venta-comprobante.ts:287`) y de las lineas con cantidad mayor a 1.
- Regla 02: refresco gratis.

## 7. Funciones de `Validaciones Venta/reglas generales de venta.sql`

Todas en el esquema `pos`. Cada regla se numera y tiene tres funciones: validar (solo lee),
aplicar (escribe) y revertir (deshace).

| Validacion | Funcion | Que hace |
|---|---|---|
| Helper | `fn_resolver_tamano_precio(_id_precio, _id_sucursal)` | Devuelve el id del tamano: `coalesce(id_eccs_tamano_pizza, id)`. Valida sucursal y activo. |
| 01 - 2 x 1 | `fn_regla_01_2_x_1_validar` | Devuelve el id de la pareja disponible, o null. |
| 01 - 2 x 1 | `fn_regla_01_2_x_1_aplicar` | Marca las dos lineas (`is_prmocion_2_x_1`, `id_pareja_2_x_1`) y pone el descuento en la mas barata. |
| 01 - 2 x 1 | `fn_regla_01_2_x_1_revertir` | Limpia a la pareja y la vuelve a emparejar si hay otra esperando. |
| 02 - Refresco gratis | `fn_regla_02_refresco_gratis_validar` | Indica si la pizza tiene derecho a refresco y no lo ha usado. |
| 02 - Refresco gratis | `fn_regla_02_refresco_gratis_aplicar` | Llena `id_origen_refresco_gratis` en la linea del refresco y pone su descuento. |
| 02 - Refresco gratis | `fn_regla_02_refresco_gratis_revertir` | Libera el refresco. |
| 03 - Reservada | `fn_regla_03_<nombre>_validar / _aplicar / _revertir` | Espacio para una regla futura. No se crea todavia. |
| Orquestador | `fn_aplicar_validaciones_venta_info` | Lock por venta; llama validar y aplicar de cada regla en orden 01, 02, 03; devuelve JSON. |
| Orquestador | `fn_revertir_validaciones_venta_info` | Llama revertir de cada regla. Lo usara el flujo de cancelar o eliminar linea. |

Total: 10 funciones (1 helper, 3 de la regla 01, 3 de la regla 02, 2 del orquestador).
La regla 03 se suma despues.

## 8. Funciones agregadas despues del diseno inicial

| Funcion | Que hace | Estado |
|---|---|---|
| `fn_tipo_pedido_aplica_2_x_1(_id_venta)` | Lee `eccs_tipo_pedido.is_aplica_2_x_1` del tipo de la venta. Uber, Didi y app movil: false. | probado |
| `fn_regla_01_2_x_1_descuento_por_cantidad(cantidad, valor)` | `floor(cantidad / 2) x valor` (calculo puro). | probado |
| `fn_regla_01_2_x_1_por_cantidad_aplicar(sucursal, linea)` | Descuento propio de una linea con cantidad 2 o mas. | probado |
| `fn_aplicar_validaciones_cantidad_venta_info(sucursal, venta, linea)` | Orquestador para cambios de cantidad (+ y -). | probado |
| `fn_recalcular_validaciones_venta(sucursal, venta)` | Limpia el 2 x 1 de toda la venta y la vuelve a evaluar linea por linea. Lo usa el cambio de tipo de venta. | probado |

Las funciones del carrito (eliminar, +, -, cambio de tipo de venta) estan en `carrito funciones/carrito_funciones.sql`.

## 9. Precio de 1 sola y precio 2 x 1 (lineas de especialidad)

En `eccs_producto_servicio_precios`, cada fila de especialidad tiene dos precios:
- `precio_1_sola_selector`: lo que cuesta la pizza sola (igual al precio del tamano, por ejemplo Mediana 225).
- `precio`: lo que cuesta cada pizza cuando entra al 2 x 1 (por ejemplo Mediana BBQ Chicken 355).

`fn_precios_especialidad(_id_precio)` devuelve los dos precios, o ninguna fila si la fila no maneja precio de 1 sola
(tamanos, pizza armada, refrescos). Esas lineas no cambian de precio con el 2 x 1.

| Situacion de la linea | valor_unitario | descuento |
|---|---|---|
| Sola (cantidad 1, sin pareja) | `precio_1_sola_selector` | 0 |
| Emparejada con otra pizza del mismo tamano | `precio` (2 x 1) en las dos | la mas barata = su valor_unitario |
| Cantidad N de 2 o mas | `precio` (2 x 1) | N x precio - (N/2 x precio + (N mod 2) x precio_1_sola) |
| Venta de plataforma (Uber, Didi, app) | sin 2 x 1; queda en precio de 1 sola | 0 |

Quien cambia el precio:
- `fn_regla_01_2_x_1_aplicar`: sube las dos lineas al precio 2 x 1 al emparejarlas.
- `fn_regla_01_2_x_1_revertir`: baja las lineas al precio de 1 sola al deshacer el 2 x 1.
- `fn_regla_01_2_x_1_por_cantidad_aplicar`: precio 2 x 1 y descuento por cantidad (cantidad 3 = un par + una sola).
- `fn_recalcular_validaciones_venta`: al limpiar, devuelve las lineas marcadas a su precio de 1 sola y re-evalua.
- `fn_update_tipo_venta`: ya no reprecia las lineas de especialidad con precio de 1 sola ni las armadas.

Pendiente: definir si en plataforma la pizza debe cobrar `precio_plataforma` (hoy queda en precio de 1 sola).
