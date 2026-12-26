--======================================================================================================================
-- Funciones de facturacion
--
-- Indice (estado):
--   1. facturacion.fn_create_eccs_cliente   crear o actualizar el cliente de la factura y ligarlo a la venta
--                                           [listo, probado]
--   2. facturacion.fn_get_factura_40        informacion del CFDI 4.0 (descuento 2 x 1 prorrateado en la pareja)
--                                           [listo, probado: timbro la venta 984]
--
-- Las funciones se registran aqui tal como estan instaladas en la base, con el cambio que se les haga.
--======================================================================================================================


--======================================================================================================================
-- 1. FACTURACION: crear o actualizar el cliente de la factura
-- facturacion.fn_create_eccs_cliente (la que llama FacturaQuery.crearCliente)
--
-- Problema: la busqueda del cliente usaba sucursal + nombre + telefono, pero eccs_cliente tiene nombre UNICO
-- (uq_eccs_cliente_nombre) y rfc UNICO (uq_eccs_cliente_rfc). Si el cliente existia con otro telefono u otra sucursal,
-- no se encontraba, se intentaba otro INSERT y fallaba con "duplicate key".
--
-- Cambio:
--   1. Se busca primero por RFC y despues por nombre (sin importar sucursal ni telefono), igual que las restricciones.
--   2. El RFC generico (XAXX010101000 / XEXX010101000) NO se usa para buscar: lo comparten muchas personas y
--      coincidia con el cliente generico de mostrador. Con RFC generico se busca solo por nombre.
--   3. Nunca se busca ni se modifica al cliente predeterminado (el generico de mostrador de cada sucursal).
--      La venta deja de apuntar al generico y apunta al cliente de la factura.
--   4. Al reutilizar un cliente se actualiza tambien su sucursal con la de la venta (no se duplica el cliente).
--   5. Si el nombre ya es de un cliente con OTRO RFC real, o el RFC es de un cliente y el nombre de otro, se regresa
--      success false con un mensaje claro en vez de pisar datos de otro cliente.
--   6. El INSERT ahora guarda el rfc (antes solo se guardaba al actualizar).
--   7. Al actualizar no se borra el RFC ni el telefono guardados cuando no llegan.
--   8. unique_violation (por ejemplo dos altas al mismo tiempo) regresa success false con un mensaje claro.
--======================================================================================================================
CREATE OR REPLACE FUNCTION facturacion.fn_create_eccs_cliente(_id integer, _idempleado integer, _nombre character varying, _rfc character varying, _telefono bigint, _codigopostal character varying, _correo character varying, _id_regimenfical integer, _id_uso_cfdi integer)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    _id_cliente     INTEGER;
    _idsucursal     INTEGER;
    _accion         VARCHAR;
    _nombre_limpio  VARCHAR;
    _rfc_limpio     VARCHAR;
    _rfc_existente  VARCHAR;
    _es_rfc_generico BOOLEAN;
BEGIN
    -- =========================================================
    -- 1. VALIDACIONES INICIALES
    -- =========================================================
    IF _id IS NULL OR _id <= 0 THEN
        RETURN JSON_BUILD_OBJECT(
            'success', FALSE,
            'mensaje', 'El identificador de la venta no es válido.'
        );
    END IF;

    IF _nombre IS NULL OR BTRIM(_nombre) = '' THEN
        RETURN JSON_BUILD_OBJECT(
            'success', FALSE,
            'mensaje', 'El nombre del cliente es obligatorio.'
        );
    END IF;

    _nombre_limpio := BTRIM(_nombre);
    _rfc_limpio    := NULLIF(UPPER(BTRIM(_rfc)), '');
    _es_rfc_generico := COALESCE(_rfc_limpio IN ('XAXX010101000', 'XEXX010101000'), FALSE);

    -- =========================================================
    -- 2. VALIDAR VENTA Y OBTENER SUCURSAL
    -- =========================================================
    SELECT id_eccs_sucursal
    INTO _idsucursal
    FROM public.eccs_comprobante_venta
    WHERE id = _id
      AND id_eccs_estatus IN (1, 8)
      AND activo IS TRUE;

    IF NOT FOUND THEN
        RETURN JSON_BUILD_OBJECT(
            'success', FALSE,
            'mensaje', 'La venta no existe, está inactiva o no tiene un estatus permitido.',
            'id_venta', _id
        );
    END IF;

    -- =========================================================
    -- 3. BUSCAR CLIENTE EXISTENTE (primero por RFC real, despues por nombre)
    --    * eccs_cliente tiene nombre y rfc unicos, por eso no se filtra por sucursal ni telefono.
    --    * Nunca se toca al cliente predeterminado (el generico de mostrador de cada sucursal).
    --    * Un RFC generico (XAXX010101000 / XEXX010101000) lo comparten muchas personas: no sirve para buscar.
    -- =========================================================
    IF _rfc_limpio IS NOT NULL AND NOT _es_rfc_generico THEN
        SELECT id
        INTO _id_cliente
        FROM public.eccs_cliente
        WHERE UPPER(BTRIM(rfc)) = _rfc_limpio
          AND predeterminado IS NOT TRUE
        ORDER BY id
        LIMIT 1;

        -- El RFC es de un cliente, pero el nombre ya es de otro: no se puede cambiar el nombre sin chocar.
        IF _id_cliente IS NOT NULL
           AND EXISTS (
               SELECT 1
               FROM public.eccs_cliente
               WHERE id <> _id_cliente
                 AND LOWER(BTRIM(nombre)) = LOWER(_nombre_limpio)
           ) THEN
            RETURN JSON_BUILD_OBJECT(
                'success', FALSE,
                'mensaje', 'El RFC ' || _rfc_limpio || ' ya pertenece a otro cliente y el nombre "' || _nombre_limpio
                           || '" ya está registrado en un cliente distinto. Revisa el nombre o el RFC.'
            );
        END IF;
    END IF;

    IF _id_cliente IS NULL THEN
        SELECT id, rfc
        INTO _id_cliente, _rfc_existente
        FROM public.eccs_cliente
        WHERE LOWER(BTRIM(nombre)) = LOWER(_nombre_limpio)
          AND predeterminado IS NOT TRUE
        ORDER BY id
        LIMIT 1;

        -- El nombre ya es de un cliente con OTRO RFC real: no se pisa su RFC.
        IF _id_cliente IS NOT NULL
           AND _rfc_limpio IS NOT NULL
           AND NOT _es_rfc_generico
           AND NULLIF(UPPER(BTRIM(_rfc_existente)), '') IS NOT NULL
           AND UPPER(BTRIM(_rfc_existente)) NOT IN ('XAXX010101000', 'XEXX010101000')
           AND UPPER(BTRIM(_rfc_existente)) <> _rfc_limpio THEN
            RETURN JSON_BUILD_OBJECT(
                'success', FALSE,
                'mensaje', 'El nombre "' || _nombre_limpio || '" ya está registrado con otro RFC ('
                           || UPPER(BTRIM(_rfc_existente)) || '). Revisa el nombre o el RFC.'
            );
        END IF;
    END IF;
    -- =========================================================
    -- 4. CREAR O ACTUALIZAR CLIENTE
    -- =========================================================
    IF _id_cliente IS NULL THEN
        -- CREAR CLIENTE
        INSERT INTO public.eccs_cliente
        (
            nombre,
            id_eccs_empleado,
            id_eccs_sucursal,
            telefono,
            rfc,
            codigo_postal,
            correo,
            id_sat_regimenfiscalcfdi,
            id_sat_usocfdi,
            is_ya_facturo
        )
        VALUES
        (
            _nombre_limpio,
            _idempleado,
            _idsucursal,
            _telefono,
            _rfc_limpio,
            _codigopostal,
            _correo,
            _id_regimenfical,
            _id_uso_cfdi,
            TRUE
        )
        RETURNING id INTO _id_cliente;

        _accion := 'CREADO';
    ELSE
        -- ACTUALIZAR CLIENTE EXISTENTE (si no llega RFC se conserva el que ya tenia)
        UPDATE public.eccs_cliente
        SET
            nombre = _nombre_limpio,
            id_eccs_sucursal = _idsucursal,
            telefono = COALESCE(_telefono, telefono),
            codigo_postal = _codigopostal,
            correo = _correo,
            rfc = COALESCE(_rfc_limpio, rfc),
            id_sat_regimenfiscalcfdi = _id_regimenfical,
            id_sat_usocfdi = _id_uso_cfdi
        WHERE id = _id_cliente;

        _accion := 'ACTUALIZADO';
    END IF;

    -- =========================================================
    -- 5. ASOCIAR CLIENTE A LA VENTA
    -- =========================================================
    UPDATE public.eccs_comprobante_venta
    SET id_eccs_cliente = _id_cliente
    WHERE id = _id;

    -- =========================================================
    -- 6. RESPUESTA
    -- =========================================================
    RETURN JSON_BUILD_OBJECT(
        'success', TRUE,
        'mensaje',
            CASE
                WHEN _accion = 'CREADO'
                    THEN 'Cliente creado y asociado correctamente.'
                ELSE 'Datos del cliente actualizados y asociados correctamente.'
            END,
        'accion', _accion,
        'data', JSON_BUILD_OBJECT(
            'id_cliente', _id_cliente,
            'id_venta', _id,
            'id_sucursal', _idsucursal,
            'nombre', _nombre_limpio,
            'telefono', _telefono,
            'codigo_postal', _codigopostal,
            'correo', _correo,
            'id_regimen_fiscal', _id_regimenfical,
            'id_uso_cfdi', _id_uso_cfdi
        )
    );

EXCEPTION
    WHEN unique_violation THEN
        -- Por ejemplo, dos altas del mismo cliente al mismo tiempo
        RETURN JSON_BUILD_OBJECT(
            'success', FALSE,
            'mensaje', 'No se pudo guardar el cliente: el nombre o el RFC ya existe en otro cliente.',
            'sqlstate', SQLSTATE,
            'detalle', SQLERRM
        );
END;
$function$;


--======================================================================================================================
-- 2. FACTURACION: informacion del CFDI 4.0 de una venta
-- facturacion.fn_get_factura_40 (la que llama facturacion.fn_timbrar_eccs)
--
-- Problema: la pizza gratis de una pareja 2 x 1 tiene descuento = importe (100%), su base queda en 0 y la validacion
-- "base <= 0" rechaza el comprobante: "Partida X: base=0.00 invalida (importe=355.00, descuento=355.00)".
--
-- Cambio (paso 1): el descuento de una pareja 2 x 1 (id_pareja_2_x_1) se prorratea entre las dos partidas SOLO en el
-- CFDI. Cada partida lleva la mitad del descuento total de la pareja (a la de menor id se le da el redondeo y a la otra
-- el resto, para que la suma sea exacta). El total de la factura y del descuento no cambian; el POS sigue mostrando la
-- pizza gratis en $0.00. El resto de la funcion queda igual.
--======================================================================================================================
CREATE OR REPLACE FUNCTION facturacion.fn_get_factura_40(_id_ bigint)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- Totales
    v_subtotal      numeric := 0;
    v_descuento     numeric := 0;
    v_base_total    numeric := 0;
    v_iva_total     numeric := 0;
    v_total         numeric := 0;

    -- Bloques JSON
    dataEmisor      json;
    dataReceptor    json;
    dataConceptos   json;
    dataTraslados   json;
    dataImpuestos   json;
    dataComprobante json;
    dataFinal       json;

    v_partida_error record;
BEGIN
    -- 1. Partidas calculadas una sola vez
    CREATE TEMP TABLE IF NOT EXISTS tmp_partidas_cfdi (
        id_linea     bigint,
        descripcion  text,
        cantidad     numeric,
        valor_unit   numeric,
        importe      numeric,
        descuento    numeric,
        base         numeric,
        iva          numeric
    ) ON COMMIT DROP;

    TRUNCATE tmp_partidas_cfdi;

    -- El descuento de una pareja 2 x 1 se reparte entre sus dos partidas (la pizza gratis no puede quedar con base 0)
    INSERT INTO tmp_partidas_cfdi
    SELECT
        datos.id,
        datos.producto_descripcion,
        datos.cantidad,
        datos.valor_unitario,
        datos.importe,
        datos.descuento_cfdi,
        datos.importe - datos.descuento_cfdi,
        ROUND((datos.importe - datos.descuento_cfdi) * 0.16, 2)
    FROM (
        SELECT
            i.id,
            i.producto_descripcion,
            i.cantidad,
            i.valor_unitario,
            ROUND(i.cantidad * i.valor_unitario, 2) AS importe,
            CASE
                WHEN pareja.id IS NULL
                    THEN ROUND(COALESCE(i.descuento, 0), 2)
                WHEN i.id < pareja.id
                    THEN ROUND((COALESCE(i.descuento, 0) + COALESCE(pareja.descuento, 0)) / 2, 2)
                ELSE ROUND(COALESCE(i.descuento, 0) + COALESCE(pareja.descuento, 0), 2)
                     - ROUND((COALESCE(i.descuento, 0) + COALESCE(pareja.descuento, 0)) / 2, 2)
            END AS descuento_cfdi
        FROM eccs_comprobante_venta_info i
        LEFT JOIN eccs_comprobante_venta_info pareja
               ON pareja.id = i.id_pareja_2_x_1
              AND pareja.activo IS TRUE
        WHERE i.id_eccs_comprobante_venta = _id_
          AND i.activo IS TRUE
    ) datos;

    IF NOT EXISTS (SELECT 1 FROM tmp_partidas_cfdi) THEN
        RAISE EXCEPTION 'Comprobante % no tiene partidas activas', _id_;
    END IF;

    -- 2. Validaciones antes de timbrar
    FOR v_partida_error IN
        SELECT * FROM tmp_partidas_cfdi WHERE base <= 0 OR descuento < 0
    LOOP
        RAISE EXCEPTION 'Partida % (%): base=% invalida (importe=%, descuento=%)',
            v_partida_error.id_linea, v_partida_error.descripcion,
            v_partida_error.base, v_partida_error.importe, v_partida_error.descuento;
    END LOOP;

    -- 3. Totales
    SELECT SUM(importe), SUM(descuento), SUM(base), SUM(iva)
    INTO v_subtotal, v_descuento, v_base_total, v_iva_total
    FROM tmp_partidas_cfdi;

    v_total := v_subtotal - v_descuento + v_iva_total;

    -- 4. Emisor
    dataEmisor := (
        SELECT row_to_json(datos) FROM (
            SELECT
                t.rfc            AS "Rfc",
                t.razonsocial    AS "Nombre",
                r.codigo         AS "RegimenFiscal"
            FROM eccs_comprobante_venta v
            INNER JOIN eccs_tipo_comprobante t ON t.id = v.id_eccs_tipo_comprobante
            INNER JOIN sat_regimenfiscalcfdi r ON r.id = t.id_sat_regimenfiscalcfdi
            WHERE v.id = _id_
        ) datos
    );

    -- 5. Receptor
    dataReceptor := (
        SELECT row_to_json(datos) FROM (
            SELECT
                c.rfc                     AS "Rfc",
                c.nombre                  AS "Nombre",
                c.codigo_postal::varchar  AS "DomicilioFiscalReceptor",
                r.codigo                  AS "RegimenFiscalReceptor",
                u.codigo                  AS "UsoCFDI"
            FROM eccs_comprobante_venta v
            INNER JOIN eccs_cliente c ON c.id = v.id_eccs_cliente
            INNER JOIN sat_regimenfiscalcfdi r ON r.id = c.id_sat_regimenfiscalcfdi
            INNER JOIN sat_usocfdi u ON u.id = c.id_sat_usocfdi
            WHERE v.id = _id_
        ) datos
    );

    -- 6. Conceptos
    dataConceptos := (
        SELECT json_agg(
            json_build_object(
                'ClaveProdServ', '50192100',
                'NoIdentificacion', 'N/A',
                'Cantidad', cantidad::varchar,
                'ClaveUnidad', 'E48',
                'Unidad', 'UNIDAD',
                'Descripcion', descripcion,
                'ValorUnitario', valor_unit::varchar,
                'Importe', to_char(importe, 'FM999999999999990.00'),
                'Descuento', to_char(descuento, 'FM999999999999990.00'),
                'ObjetoImp', '02',
                'Impuestos', json_build_object(
                    'Traslados', json_build_array(
                        json_build_object(
                            'Base', to_char(base, 'FM999999999999990.00'),
                            'Impuesto', '002',
                            'TipoFactor', 'Tasa',
                            'TasaOCuota', '0.160000',
                            'Importe', to_char(iva, 'FM999999999999990.00')
                        )
                    )
                )
            )
        )
        FROM tmp_partidas_cfdi
    );

    -- 7. Traslados globales e impuestos
    dataTraslados := json_build_array(
        json_build_object(
            'Base', to_char(v_base_total, 'FM999999999999990.00'),
            'Impuesto', '002',
            'TipoFactor', 'Tasa',
            'TasaOCuota', '0.160000',
            'Importe', to_char(v_iva_total, 'FM999999999999990.00')
        )
    );

    dataImpuestos := json_build_object(
        'TotalImpuestosTrasladados', to_char(v_iva_total, 'FM999999999999990.00'),
        'Traslados', dataTraslados
    );

    -- 8. Comprobante
    dataComprobante := (
        SELECT json_build_object(
            'Version', '4.0',
            'Serie', t.serie,
            'Folio', v.folio::varchar,
            'Fecha', to_char(v.fecha_creacion, 'YYYY-MM-DD"T"HH24:MI:SS'),
            'FormaPago', fp.codigo,
            'NoCertificado', t.numerocertificado,
            'CondicionesDePago', 'NA',
            'SubTotal', to_char(v_subtotal, 'FM999999999999990.00'),
            'Descuento', to_char(v_descuento, 'FM999999999999990.00'),
            'Moneda', m.prefijo,
            'TipoCambio', '1',
            'Total', to_char(v_total, 'FM999999999999990.00'),
            'TipoDeComprobante', sc.indice,
            'Exportacion', ex.codigo,
            'MetodoPago', mp.codigo,
            'LugarExpedicion', t.cp,
            'Emisor', dataEmisor,
            'Receptor', dataReceptor,
            'Conceptos', dataConceptos,
            'Impuestos', dataImpuestos
        )
        FROM eccs_comprobante_venta v
        INNER JOIN eccs_moneda m ON m.id = v.id_eccs_moneda
        INNER JOIN eccs_tipo_comprobante t ON t.id = v.id_eccs_tipo_comprobante
        INNER JOIN sat_forma_pago fp ON fp.id = v.id_sat_forma_pago
        INNER JOIN sat_exportacion ex ON ex.id = v.id_sat_exportacion
        INNER JOIN sat_comprobantes sc ON sc.id = v.id_sat_comprobantes
        INNER JOIN sat_metodo_pago mp ON mp.id = v.id_sat_metodo_pago
        WHERE v.id = _id_
    );

    -- 9. JSON final
    dataFinal := json_strip_nulls(
        json_build_object(
            'Comprobante', dataComprobante,
            'CamposPDF', json_build_object(
                'tipoComprobante', 'FACTURA',
                'Comentarios', 'Generada desde ECCS - AriesERP 2025'
            )
        )
    );

    -- 10. Debug
--     IF _debug THEN
--         RAISE NOTICE 'subtotal=% descuento=% base=% iva=% total=%',
--             v_subtotal, v_descuento, v_base_total, v_iva_total, v_total;
--         RAISE NOTICE 'Emisor: %', dataEmisor;
--         RAISE NOTICE 'Receptor: %', dataReceptor;
--         RAISE NOTICE 'Conceptos: %', dataConceptos;
--         RAISE NOTICE 'Impuestos: %', dataImpuestos;
--     END IF;

    RETURN dataFinal;
END;
$function$;
