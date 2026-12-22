-- =====================================================================
-- REPORTE DE CORTE DE CAJA
-- Parametro: :id_corte  (eccs_cortes.id)
-- =====================================================================


-- ---------------------------------------------------------------------
-- QUERY 1: TOTALES DEL CORTE
-- Fondo, saldo, pizzas, otros, plataformas, pagos, notas.
-- Pizzas: eccs_producto_servicio.is_pizza_tamano
-- Aplicacion: tipo pedido 160 (UBER EATS) | Didi: tipo pedido 159
-- Pagos: forma de pago 1 = Efectivo, 4 = T. credito, 18 = Tarjeta
-- ---------------------------------------------------------------------
WITH ventas AS (
    SELECT eccs_comprobante_venta.id,
           eccs_comprobante_venta.id_eccs_tipo_pedido
    FROM eccs_cortes_info
    JOIN eccs_comprobante_venta
      ON eccs_comprobante_venta.id = eccs_cortes_info.id_eccs_comprobante_venta
    WHERE eccs_cortes_info.id_eccs_corte = :id_corte
      AND eccs_cortes_info.activo
      AND eccs_comprobante_venta.activo
      AND eccs_comprobante_venta.fecha_cancelacion IS NULL
),
productos AS (
    SELECT
        COALESCE(SUM(cantidad * valor_unitario - descuento), 0) AS total,
        COALESCE(SUM(cantidad * valor_unitario - descuento)
            FILTER (WHERE eccs_producto_servicio.is_pizza_tamano), 0) AS pizzas,
        COALESCE(SUM(cantidad * valor_unitario - descuento)
            FILTER (WHERE ventas.id_eccs_tipo_pedido = 160), 0) AS aplicacion,
        COALESCE(SUM(cantidad * valor_unitario - descuento)
            FILTER (WHERE ventas.id_eccs_tipo_pedido = 159), 0) AS didi
    FROM ventas
    JOIN eccs_comprobante_venta_info
      ON eccs_comprobante_venta_info.id_eccs_comprobante_venta = ventas.id
     AND eccs_comprobante_venta_info.activo
    LEFT JOIN eccs_producto_servicio
      ON eccs_producto_servicio.id = eccs_comprobante_venta_info.id_eccs_producto_servicio
),
pagos AS (
    SELECT
        COALESCE(SUM(importe) FILTER (WHERE id_sat_forma_pago = 1), 0)        AS efectivo,
        COALESCE(SUM(importe) FILTER (WHERE id_sat_forma_pago IN (4, 18)), 0) AS tarjeta
    FROM ventas
    JOIN eccs_comprobante_pagos
      ON eccs_comprobante_pagos.id_eccs_comprobante_venta = ventas.id
     AND eccs_comprobante_pagos.activo
),
notas AS (
    SELECT
        COUNT(*) FILTER (WHERE eccs_comprobante_venta.fecha_cancelacion IS NULL) AS vendidas,
        COUNT(*) FILTER (WHERE eccs_comprobante_venta.fecha_cancelacion IS NOT NULL) AS canceladas,
        COUNT(*) FILTER (WHERE eccs_comprobante_venta.fecha_cancelacion IS NULL
                           AND eccs_tipo_pedido.id_eccs_plataforma = 2) AS telefono,
        COUNT(*) FILTER (WHERE eccs_comprobante_venta.fecha_cancelacion IS NULL
                           AND eccs_comprobante_venta.id_eccs_cliente_domicilio IS NOT NULL) AS domicilio,
        MAX(eccs_comprobante_venta.folio) AS ultima_nota
    FROM eccs_cortes_info
    JOIN eccs_comprobante_venta
      ON eccs_comprobante_venta.id = eccs_cortes_info.id_eccs_comprobante_venta
    JOIN eccs_tipo_pedido
      ON eccs_tipo_pedido.id = eccs_comprobante_venta.id_eccs_tipo_pedido
    WHERE eccs_cortes_info.id_eccs_corte = :id_corte
      AND eccs_cortes_info.activo
      AND eccs_comprobante_venta.activo
)
SELECT
    eccs_cortes.monto_apertura                  AS fondo_caja,
    eccs_cortes.monto_apertura + pagos.efectivo AS saldo_en_caja,
    productos.pizzas                            AS total_pizzas,
    productos.total - productos.pizzas          AS total_otros_productos,
    productos.aplicacion                        AS aplicacion,
    productos.didi                              AS plataforma_didi,
    pagos.efectivo                              AS pagos_efectivo,
    pagos.tarjeta                               AS pagos_tarjeta,
    productos.total                             AS total_ventas_acumuladas,
    notas.vendidas                              AS notas_vendidas,
    notas.canceladas                            AS notas_canceladas,
    notas.telefono                              AS ordenes_por_telefono,
    notas.domicilio                             AS ordenes_a_domicilio,
    notas.ultima_nota                           AS ultima_nota_generada
FROM eccs_cortes, productos, pagos, notas
WHERE eccs_cortes.id = :id_corte;


-- ---------------------------------------------------------------------
-- QUERY 2: REFRESCOS POR TAMANO
-- Usa eccs_producto_servicio.is_refresco (los ids de clasificacion
-- cambian por sucursal).
-- ---------------------------------------------------------------------
WITH ventas AS (
    SELECT eccs_comprobante_venta.id
    FROM eccs_cortes_info
    JOIN eccs_comprobante_venta
      ON eccs_comprobante_venta.id = eccs_cortes_info.id_eccs_comprobante_venta
    WHERE eccs_cortes_info.id_eccs_corte = :id_corte
      AND eccs_cortes_info.activo
      AND eccs_comprobante_venta.activo
      AND eccs_comprobante_venta.fecha_cancelacion IS NULL
)
-- Tamano: eccs_producto_servicio_precios se une a si misma
-- (id_eccs_tamano_pizza -> renglon del tamano), por eso lleva alias.
SELECT
    eccs_producto_servicio.descripcion || ' ' ||
        COALESCE(tamano.descripcion,
                 eccs_producto_servicio_precios.descripcion,
                 eccs_producto_servicio.tamano, '')  AS descripcion,
    SUM(eccs_comprobante_venta_info.cantidad)        AS cantidad,
    SUM(eccs_comprobante_venta_info.cantidad * eccs_comprobante_venta_info.valor_unitario
        - eccs_comprobante_venta_info.descuento)     AS total
FROM ventas
JOIN eccs_comprobante_venta_info
  ON eccs_comprobante_venta_info.id_eccs_comprobante_venta = ventas.id
 AND eccs_comprobante_venta_info.activo
JOIN eccs_producto_servicio
  ON eccs_producto_servicio.id = eccs_comprobante_venta_info.id_eccs_producto_servicio
LEFT JOIN eccs_producto_servicio_precios
  ON eccs_producto_servicio_precios.id = eccs_comprobante_venta_info.id_eccs_producto_servicio_precios
LEFT JOIN eccs_producto_servicio_precios AS tamano
  ON tamano.id = eccs_producto_servicio_precios.id_eccs_tamano_pizza
WHERE eccs_producto_servicio.is_refresco
GROUP BY eccs_producto_servicio.descripcion,
         tamano.descripcion,
         eccs_producto_servicio_precios.descripcion,
         eccs_producto_servicio.tamano
ORDER BY 1;


-- ---------------------------------------------------------------------
-- QUERY 3: CAJAS UTILIZADAS EN EL CORTE
-- Como funciona:
--   1. ventas: ventas activas y no canceladas del corte (:id_corte).
--   2. Se toman sus lineas activas (eccs_comprobante_venta_info).
--   3. La caja de cada linea se resuelve por dos caminos:
--      - Pizzas: la linea apunta a eccs_producto_servicio_precios; ese
--        renglon apunta con id_eccs_tamano_pizza al renglon del tamano
--        (autounion, alias tamano) y ese trae id_eccs_caja_pizza_uso.
--      - Otros productos (alitas, papas, etc.):
--        eccs_producto_servicio.id_tamano_caja.
--      COALESCE usa el primero que exista; las lineas sin caja
--      (refrescos, ingredientes) quedan fuera por el JOIN.
--   4. Se suma la cantidad por caja. En un 2x1 la cantidad ya trae las
--      2 piezas (el descuento va aparte), por eso cuenta 2 cajas.
-- ---------------------------------------------------------------------
WITH ventas AS (
    SELECT eccs_comprobante_venta.id
    FROM eccs_cortes_info
    JOIN eccs_comprobante_venta
      ON eccs_comprobante_venta.id = eccs_cortes_info.id_eccs_comprobante_venta
    WHERE eccs_cortes_info.id_eccs_corte = :id_corte
      AND eccs_cortes_info.activo
      AND eccs_comprobante_venta.activo
      AND eccs_comprobante_venta.fecha_cancelacion IS NULL
)
SELECT
    eccs_caja_pizza.descripcion                 AS descripcion,
    SUM(eccs_comprobante_venta_info.cantidad)   AS cantidad
FROM ventas
JOIN eccs_comprobante_venta_info
  ON eccs_comprobante_venta_info.id_eccs_comprobante_venta = ventas.id
 AND eccs_comprobante_venta_info.activo
JOIN eccs_producto_servicio
  ON eccs_producto_servicio.id = eccs_comprobante_venta_info.id_eccs_producto_servicio
LEFT JOIN eccs_producto_servicio_precios
  ON eccs_producto_servicio_precios.id = eccs_comprobante_venta_info.id_eccs_producto_servicio_precios
LEFT JOIN eccs_producto_servicio_precios AS tamano
  ON tamano.id = eccs_producto_servicio_precios.id_eccs_tamano_pizza
JOIN eccs_caja_pizza
  ON eccs_caja_pizza.id = COALESCE(tamano.id_eccs_caja_pizza_uso, eccs_producto_servicio.id_tamano_caja)
GROUP BY eccs_caja_pizza.id, eccs_caja_pizza.descripcion
ORDER BY eccs_caja_pizza.id;
