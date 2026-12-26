--======================================================================================================================
-- Funciones de la pantalla de pago ("Pago de venta actual" / Confirmacion de venta)
--
-- Indice (estado):
--   1. pos.fn_get_data_pago   datos de la venta, productos y formas de pago   [listo, falta probar]
--
-- Las funciones se registran aqui tal como estan instaladas en la base, con el cambio que se les haga.
--======================================================================================================================


--======================================================================================================================
-- 1. PAGOS: datos de la pantalla de pago
-- pos.fn_get_data_pago (la que llama PagosQuery.getDataPago)
-- Cambio: promo = '2x1' solo en la linea que lleva el beneficio del 2 x 1 (la gratis de la pareja o la linea con
-- cantidad 2 o mas): is_prmocion_2_x_1 y descuento mayor a 0. Antes se marcaban las dos lineas de la pareja.
--======================================================================================================================
CREATE OR REPLACE FUNCTION pos.fn_get_data_pago(_venta integer)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    dataventa     json;
    dataproductos json;
    lstpagos      json;
    _total        numeric;
    _sucursal     int;
    _telefonos    varchar;
    _pagado       numeric;
    _efectivo     numeric;
    _tarjeta      numeric;
    _cupon        numeric;
    _cambio       numeric;
BEGIN

    IF _venta IS NULL OR _venta <= 0 THEN
        RAISE EXCEPTION 'Agrega una venta válida.';
    END IF;

    select id_eccs_sucursal into _sucursal from public.eccs_comprobante_venta where id = _venta;

    SELECT STRING_AGG(numero, ', ') into _telefonos
    FROM public.eccs_sucursal_directorio_telefonico
    WHERE id_eccs_sucursal = _sucursal;
    -------------------------------------------------------------------------
    -- TOTAL DE LA VENTA (con descuento aplicado, ej. 2x1)
    -------------------------------------------------------------------------
    SELECT ROUND(COALESCE(SUM(eccs_comprobante_venta_info.cantidad * eccs_comprobante_venta_info.valor_unitario
                              - COALESCE(eccs_comprobante_venta_info.descuento, 0)), 0), 0)
      INTO _total
      FROM eccs_comprobante_venta_info
     WHERE eccs_comprobante_venta_info.id_eccs_comprobante_venta = _venta
       AND eccs_comprobante_venta_info.activo IS TRUE;

    -------------------------------------------------------------------------
    -- PAGADO: total, efectivo, tarjeta, cupón y cambio
    -- Las filas de cupón se guardan con forma de pago 1, por eso el
    -- efectivo excluye las filas con id_eccs_cupon.
    -------------------------------------------------------------------------
    SELECT COALESCE(SUM(ROUND(eccs_comprobante_pagos.importe, 0)), 0),
           COALESCE(SUM(ROUND(eccs_comprobante_pagos.importe, 0))
                    FILTER (WHERE eccs_comprobante_pagos.id_eccs_cupon IS NULL
                              AND eccs_comprobante_pagos.id_sat_forma_pago = 1), 0),
           COALESCE(SUM(ROUND(eccs_comprobante_pagos.importe, 0))
                    FILTER (WHERE eccs_comprobante_pagos.id_eccs_cupon IS NULL
                              AND eccs_comprobante_pagos.id_sat_forma_pago = 18), 0),
           COALESCE(SUM(ROUND(eccs_comprobante_pagos.importe, 0))
                    FILTER (WHERE eccs_comprobante_pagos.id_eccs_cupon IS NOT NULL), 0),
           COALESCE(SUM(eccs_comprobante_pagos.cambio_devuelto), 0)
      INTO _pagado, _efectivo, _tarjeta, _cupon, _cambio
      FROM eccs_comprobante_pagos
     WHERE eccs_comprobante_pagos.id_eccs_comprobante_venta = _venta
       AND eccs_comprobante_pagos.activo IS TRUE;

    -------------------------------------------------------------------------
    -- DATOS GENERALES DE LA VENTA Y MONTOS PAGADOS
    -------------------------------------------------------------------------
    dataventa := (
        SELECT row_to_json(datos)
        FROM (
            SELECT
                _total                                                              AS total,
                _efectivo                                                           AS efectivo,
                _tarjeta                                                            AS tarjeta,
                _cupon                                                              AS cupon_descuento,
                _cambio                                                             AS cambio,
                _pagado                                                             AS total_pagado,
                (_total - _pagado)                                                  AS saldo_pendiente_modal,
                _total                              AS saldo_pendiente,
                TO_CHAR(eccs_comprobante_venta.fecha_creacion, 'DD/MM/YYYY HH24:MI:SS') AS fecha_creacion,
                eccs_tipo_comprobante.serie || '-' || LPAD(eccs_comprobante_venta.folio::text, 8, '0') AS folio,
                eccs_tipo_pedido.id_eccs_plataforma,
                eccs_comprobante_venta.id_eccs_estatus,
                eccs_sucursal.descripcion                                           AS descripcion,
                eccs_sucursal_domicilio.direccion                                   AS direccion,
                eccs_cliente.nombre                                                 AS nombre,
                eccs_cliente_domicilio.lada                                         AS lada,
                coalesce( eccs_cliente_domicilio.telefono, _telefonos)              AS telefonos,
                eccs_cliente_domicilio.lada,
                eccs_cliente_domicilio.telefono,
                eccs_cliente_domicilio.calle,
                eccs_cliente_domicilio.fraccionamiento,

                eccs_estatus.descripcion                                            AS estatus,
                (
                    SELECT eccs_comprobante_pagos_cupon.codigo
                      FROM eccs_comprobante_pagos
                           INNER JOIN eccs_comprobante_pagos_cupon
                                   ON eccs_comprobante_pagos_cupon.id = eccs_comprobante_pagos.id_eccs_cupon
                     WHERE eccs_comprobante_pagos.id_eccs_comprobante_venta = _venta
                       AND eccs_comprobante_pagos.activo IS TRUE
                     LIMIT 1
                )                                                                   AS cupon_codigo
            FROM eccs_comprobante_venta
                INNER JOIN eccs_sucursal            ON eccs_sucursal.id = eccs_comprobante_venta.id_eccs_sucursal
                INNER JOIN eccs_sucursal_domicilio  ON eccs_sucursal_domicilio.id_eccs_sucursal = eccs_comprobante_venta.id_eccs_sucursal
                INNER JOIN eccs_cliente             ON eccs_cliente.id = eccs_comprobante_venta.id_eccs_cliente
                LEFT  JOIN eccs_cliente_domicilio ON eccs_cliente_domicilio.id = eccs_comprobante_venta.id_eccs_cliente_domicilio
                INNER JOIN eccs_estatus             ON eccs_estatus.id = eccs_comprobante_venta.id_eccs_estatus
                INNER JOIN eccs_tipo_comprobante    ON eccs_tipo_comprobante.id = eccs_comprobante_venta.id_eccs_tipo_comprobante
                INNER JOIN eccs_tipo_pedido ON eccs_tipo_pedido.id = eccs_comprobante_venta.id_eccs_tipo_pedido

            WHERE eccs_comprobante_venta.id = _venta
            LIMIT 1
        ) datos
    );

    -------------------------------------------------------------------------
    -- PRODUCTOS DE LA VENTA
    -- instruccionesEspeciales: NULL si viene null, vacío, en blanco o '-'
    -- promo: '2x1' solo en la linea que lleva el beneficio (descuento mayor a 0)
    -------------------------------------------------------------------------
    dataproductos := (
        SELECT COALESCE(json_agg(row_to_json(datos) ORDER BY datos.id), '[]'::json)
        FROM (
            SELECT
                eccs_comprobante_venta_info.id                                      AS id,
                eccs_comprobante_venta_info.producto_descripcion                    AS nombre,
                eccs_comprobante_venta_info.tamano                                  AS descripcion,
                eccs_comprobante_venta_info.valor_unitario                          AS precio,
                eccs_comprobante_venta_info.cantidad                                AS cantidad,
                COALESCE(eccs_comprobante_venta_info.descuento, 0)                  AS descuento,
                (eccs_comprobante_venta_info.cantidad * eccs_comprobante_venta_info.valor_unitario
                    - COALESCE(eccs_comprobante_venta_info.descuento, 0))           AS importe,
                CASE WHEN eccs_comprobante_venta_info.is_prmocion_2_x_1 IS TRUE
                          AND COALESCE(eccs_comprobante_venta_info.descuento, 0) > 0
                     THEN '2x1' ELSE NULL END                                       AS promo,
                NULLIF(NULLIF(BTRIM(eccs_comprobante_venta_info.comentario_1), ''), '-') AS "instruccionesEspeciales"
            FROM eccs_comprobante_venta_info
            WHERE eccs_comprobante_venta_info.id_eccs_comprobante_venta = _venta
              AND eccs_comprobante_venta_info.activo IS TRUE
        ) datos
    );

    -------------------------------------------------------------------------
    -- LISTA DE FORMAS DE PAGO (1 = Efectivo, 18 = Tarjeta, 99 = Efectivo y Tarjeta)
    -------------------------------------------------------------------------
    lstpagos := (
        SELECT json_agg(row_to_json(datos))
        FROM (
            SELECT id, descripcion
            FROM sat_forma_pago
            WHERE id IN (1, 18, 99)
              AND activo IS TRUE
            ORDER BY descripcion
        ) datos
    );

    RETURN json_build_object(
        'success', true,
        'mensaje', 'folio encontrado',
        'dataventa', dataventa,
        'dataproductos', dataproductos,
        'lstpagos', lstpagos
    );
END;
$function$;
