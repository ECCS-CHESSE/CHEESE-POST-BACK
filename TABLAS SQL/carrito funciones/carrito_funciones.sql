--======================================================================================================================
-- Funciones del carrito de venta ("Resumen de venta")
--
-- Todas las acciones del carrito que cambian lineas de eccs_comprobante_venta_info deben pasar por las
-- validaciones de venta (ver Validaciones Venta/reglas generales de venta.sql):
--   * agregar  -> fn_aplicar_validaciones_venta_info
--   * eliminar / cambiar cantidad -> fn_revertir_validaciones_venta_info
--
-- Indice (estado):
--   1. pos.fn_eliminar_producto_comprobante_ventas_info   boton eliminar     [listo, falta probar]
--   2. pos.fn_carrito_aumentar_cantidad                   boton +            [listo, falta probar]
--   3. pos.fn_carrito_disminuir_cantidad                  boton -            [listo, falta probar]
--   4. pos.fn_carrito_cambiar_cantidad                    + y - (backend)    [listo, probado]
--   5. pos.fn_update_tipo_venta                           cambio tipo venta  [listo, probado]
--   6. pos.fn_get_data_comprobante_ventas_info            detalle / etiqueta 2x1  [listo, falta probar]
--   (reemplazan a controlventas.fn_item_aumenta; ver arquitectura.md)
--
-- Las funciones se van agregando una por una, abajo de la anterior.
--======================================================================================================================


--======================================================================================================================
-- 1. CARRITO: eliminar una linea
-- pos.fn_eliminar_producto_comprobante_ventas_info (la que llama el backend Java)
-- Cambio: antes de borrar, se da de baja la linea y se revierten las validaciones, para que la
-- pareja del 2 x 1 quede libre y vuelva a emparejarse con otra pizza si la hay.
--======================================================================================================================
create or replace function "pos".fn_eliminar_producto_comprobante_ventas_info(
    _id_sucursal integer,
    _id          integer
) returns json
    language plpgsql
as
$$
DECLARE
    _id_producto_produccion BIGINT;
    _numero_detalles        INTEGER := 0;
    _id_venta               INTEGER;
BEGIN
    -------------------------------------------------------------------------
    -- 0. Revertir las validaciones de la linea (2 x 1, ...) antes de borrarla.
    --    Primero se da de baja para que no pueda volver a emparejarse.
    -------------------------------------------------------------------------
    SELECT public.eccs_comprobante_venta_info.id_eccs_comprobante_venta
    INTO _id_venta
    FROM public.eccs_comprobante_venta_info
    WHERE public.eccs_comprobante_venta_info.id = _id;

    IF FOUND THEN
        UPDATE public.eccs_comprobante_venta_info
        SET activo = FALSE
        WHERE public.eccs_comprobante_venta_info.id = _id;

        PERFORM "pos".fn_revertir_validaciones_venta_info(_id_sucursal, _id_venta, _id);
    END IF;

    -------------------------------------------------------------------------
    -- 1. Obtener el encabezado de producción asociado a la línea de venta.
    -------------------------------------------------------------------------
    SELECT
        public.eccs_venta_produccion.id
    INTO
        _id_producto_produccion
    FROM public.eccs_venta_produccion
    WHERE public.eccs_venta_produccion.id_eccs_sucursal = _id_sucursal
      AND (
          public.eccs_venta_produccion.id_eccs_comprobante_venta_info = _id
          OR public.eccs_venta_produccion.id = (
              SELECT
                  public.eccs_comprobante_venta_info.id_eccs_venta_produccion
              FROM public.eccs_comprobante_venta_info
              WHERE public.eccs_comprobante_venta_info.id = _id
          )
      )
    LIMIT 1;

    -------------------------------------------------------------------------
    -- 2. Eliminar los ingredientes del detalle de producción.
    -------------------------------------------------------------------------
    IF _id_producto_produccion IS NOT NULL THEN
        DELETE FROM public.eccs_venta_produccion_detalle
        WHERE public.eccs_venta_produccion_detalle.id_eccs_venta_produccion =
              _id_producto_produccion;

        GET DIAGNOSTICS _numero_detalles = ROW_COUNT;

        ---------------------------------------------------------------------
        -- 3. Romper la referencia de la línea de venta al encabezado.
        ---------------------------------------------------------------------
        UPDATE public.eccs_comprobante_venta_info
        SET id_eccs_venta_produccion = NULL
        WHERE public.eccs_comprobante_venta_info.id = _id;

        ---------------------------------------------------------------------
        -- 4. Eliminar el encabezado de producción.
        ---------------------------------------------------------------------
        DELETE FROM public.eccs_venta_produccion
        WHERE public.eccs_venta_produccion.id = _id_producto_produccion
          AND public.eccs_venta_produccion.id_eccs_sucursal = _id_sucursal;
    END IF;

    -------------------------------------------------------------------------
    -- 5. Eliminar la línea del comprobante de venta.
    -------------------------------------------------------------------------
    DELETE FROM public.eccs_comprobante_venta_info
    WHERE public.eccs_comprobante_venta_info.id = _id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'No se encontró la línea de venta con ID %.',
            _id;
    END IF;

    -------------------------------------------------------------------------
    -- 6. Respuesta.
    -------------------------------------------------------------------------
    RETURN json_build_object(
        'success', TRUE,
        'id_comprobante_venta_info', _id,
        'id_venta_produccion', _id_producto_produccion,
        'detalles_eliminados', _numero_detalles,
        'mensaje', 'Eliminación correcta de la venta.'
    );
EXCEPTION
    WHEN OTHERS THEN
        RETURN json_build_object(
            'success', FALSE,
            'mensaje', SQLERRM,
            'sqlstate', SQLSTATE,
            'data', NULL
        );
END;
$$;


--======================================================================================================================
-- 2. CARRITO: boton + (aumentar cantidad)
-- pos.fn_carrito_aumentar_cantidad
-- _id_cantidad es la NUEVA cantidad (igual que el endpoint /item/cantidad) y debe ser mayor a la actual.
--
-- Flujo:
--   1. Valida sucursal, linea activa de una venta activa de esa sucursal, y que la cantidad suba.
--   2. UPDATE cantidad. Se hace ANTES de revertir: con cantidad >= 2 la linea ya no es candidata a pareja,
--      asi la pareja que queda libre no se vuelve a emparejar con ella.
--   3. fn_revertir_validaciones_venta_info: limpia la linea y libera/re-empareja a su pareja si la tenia.
--   4. fn_aplicar_validaciones_cantidad_venta_info: aplica las reglas que dependen de la cantidad.
--======================================================================================================================
create or replace function "pos".fn_carrito_aumentar_cantidad(
    _id_sucursal integer,
    _id          integer,
    _id_cantidad integer
) returns json
    language plpgsql
as
$$
declare
    _id_venta         integer;
    _cantidad_actual  integer;
    _revertido        json;
    _validaciones     json;
    _descuento        numeric := 0;
begin
    -------------------------------------------------------------------------
    -- 1. Validaciones de entrada
    -------------------------------------------------------------------------
    if _id_sucursal is null then
        raise exception 'No existe la sucursal. %', _id_sucursal;
    end if;

    select public.eccs_comprobante_venta_info.id_eccs_comprobante_venta,
           public.eccs_comprobante_venta_info.cantidad
    into _id_venta, _cantidad_actual
    from public.eccs_comprobante_venta_info
    inner join public.eccs_comprobante_venta
        on public.eccs_comprobante_venta.id = public.eccs_comprobante_venta_info.id_eccs_comprobante_venta
    where public.eccs_comprobante_venta_info.id = _id
      and public.eccs_comprobante_venta_info.activo is true
      and public.eccs_comprobante_venta.id_eccs_sucursal = _id_sucursal
      and public.eccs_comprobante_venta.activo is true;

    if not found then
        raise exception 'No se encontro la linea % activa en la sucursal %', _id, _id_sucursal;
    end if;

    if _id_cantidad is null or _id_cantidad <= _cantidad_actual then
        raise exception 'La nueva cantidad (%) debe ser mayor a la actual (%)', _id_cantidad, _cantidad_actual;
    end if;

    -- Un solo proceso a la vez por venta
    perform pg_advisory_xact_lock(1001, _id_venta);

    -------------------------------------------------------------------------
    -- 2. Actualizar la cantidad
    -------------------------------------------------------------------------
    update public.eccs_comprobante_venta_info
    set cantidad = _id_cantidad
    where public.eccs_comprobante_venta_info.id = _id;

    -------------------------------------------------------------------------
    -- 3. Revertir las validaciones anteriores de la linea
    -------------------------------------------------------------------------
    _revertido := "pos".fn_revertir_validaciones_venta_info(_id_sucursal, _id_venta, _id);

    -------------------------------------------------------------------------
    -- 4. Aplicar las validaciones que dependen de la cantidad
    -------------------------------------------------------------------------
    _validaciones := "pos".fn_aplicar_validaciones_cantidad_venta_info(_id_sucursal, _id_venta, _id);

    select coalesce(public.eccs_comprobante_venta_info.descuento, 0)
    into _descuento
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id;

    -------------------------------------------------------------------------
    -- 5. Respuesta
    -------------------------------------------------------------------------
    return json_build_object(
        'success', true,
        'mensaje', 'Se actualizo el item correctamente.',
        'id', _id,
        'cantidad', _id_cantidad,
        'descuento', _descuento,
        'validaciones', _validaciones,
        'revertido', _revertido
    );
exception
    when others then
        return json_build_object(
            'success', false,
            'mensaje', sqlerrm,
            'sqlstate', sqlstate,
            'data', null
        );
end;
$$;


--======================================================================================================================
-- 3. CARRITO: boton - (disminuir cantidad)
-- pos.fn_carrito_disminuir_cantidad
-- _id_cantidad es la NUEVA cantidad: minimo 1 y menor a la actual. Para quitar la linea se usa eliminar
-- (con 0 se lanza excepcion, no se borra la linea).
--
-- Flujo:
--   1. Valida sucursal, linea activa de una venta activa de esa sucursal y el rango de la cantidad.
--   2. UPDATE cantidad.
--   3. fn_revertir_validaciones_venta_info: limpia el descuento anterior de la linea.
--   4. Si la cantidad nueva es 1, la linea vuelve a ser candidata a pareja: fn_aplicar_validaciones_venta_info.
--      Si es 2 o mas: fn_aplicar_validaciones_cantidad_venta_info.
--======================================================================================================================
create or replace function "pos".fn_carrito_disminuir_cantidad(
    _id_sucursal integer,
    _id          integer,
    _id_cantidad integer
) returns json
    language plpgsql
as
$$
declare
    _id_venta         integer;
    _cantidad_actual  integer;
    _id_precio        integer;
    _revertido        json;
    _validaciones     json;
    _descuento        numeric := 0;
begin
    -------------------------------------------------------------------------
    -- 1. Validaciones de entrada
    -------------------------------------------------------------------------
    if _id_sucursal is null then
        raise exception 'No existe la sucursal. %', _id_sucursal;
    end if;

    if _id_cantidad is null or _id_cantidad < 1 then
        raise exception 'La cantidad minima es 1 (recibida: %). Para quitar la linea use eliminar', _id_cantidad;
    end if;

    select public.eccs_comprobante_venta_info.id_eccs_comprobante_venta,
           public.eccs_comprobante_venta_info.cantidad,
           public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios
    into _id_venta, _cantidad_actual, _id_precio
    from public.eccs_comprobante_venta_info
    inner join public.eccs_comprobante_venta
        on public.eccs_comprobante_venta.id = public.eccs_comprobante_venta_info.id_eccs_comprobante_venta
    where public.eccs_comprobante_venta_info.id = _id
      and public.eccs_comprobante_venta_info.activo is true
      and public.eccs_comprobante_venta.id_eccs_sucursal = _id_sucursal
      and public.eccs_comprobante_venta.activo is true;

    if not found then
        raise exception 'No se encontro la linea % activa en la sucursal %', _id, _id_sucursal;
    end if;

    if _id_cantidad >= _cantidad_actual then
        raise exception 'La nueva cantidad (%) debe ser menor a la actual (%)', _id_cantidad, _cantidad_actual;
    end if;

    -- Un solo proceso a la vez por venta
    perform pg_advisory_xact_lock(1001, _id_venta);

    -------------------------------------------------------------------------
    -- 2. Actualizar la cantidad
    -------------------------------------------------------------------------
    update public.eccs_comprobante_venta_info
    set cantidad = _id_cantidad
    where public.eccs_comprobante_venta_info.id = _id;

    -------------------------------------------------------------------------
    -- 3. Revertir las validaciones anteriores de la linea
    -------------------------------------------------------------------------
    _revertido := "pos".fn_revertir_validaciones_venta_info(_id_sucursal, _id_venta, _id);

    -------------------------------------------------------------------------
    -- 4. Volver a aplicar las validaciones segun la cantidad nueva
    -------------------------------------------------------------------------
    if _id_cantidad = 1 then
        -- Con 1 unidad la linea vuelve a buscar pareja como cualquier pizza nueva
        _validaciones := "pos".fn_aplicar_validaciones_venta_info(_id_sucursal, _id_venta, _id, _id_precio);
    else
        _validaciones := "pos".fn_aplicar_validaciones_cantidad_venta_info(_id_sucursal, _id_venta, _id);
    end if;

    select coalesce(public.eccs_comprobante_venta_info.descuento, 0)
    into _descuento
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id;

    -------------------------------------------------------------------------
    -- 5. Respuesta
    -------------------------------------------------------------------------
    return json_build_object(
        'success', true,
        'mensaje', 'Se actualizo el item correctamente.',
        'id', _id,
        'cantidad', _id_cantidad,
        'descuento', _descuento,
        'validaciones', _validaciones,
        'revertido', _revertido
    );
exception
    when others then
        return json_build_object(
            'success', false,
            'mensaje', sqlerrm,
            'sqlstate', sqlstate,
            'data', null
        );
end;
$$;


--======================================================================================================================
-- 4. CARRITO: botones + y - (punto de entrada del backend)
-- pos.fn_carrito_cambiar_cantidad
-- Recibe la NUEVA cantidad y decide si la linea sube o baja:
--   nueva > actual -> fn_carrito_aumentar_cantidad
--   nueva < actual -> fn_carrito_disminuir_cantidad (con 0 devuelve error: para quitar la linea se usa eliminar)
--   nueva = actual -> error, no hay cambio
-- Es lo unico que llama el backend (modulo pos/carrito) para los botones + y -.
--======================================================================================================================
create or replace function "pos".fn_carrito_cambiar_cantidad(
    _id_sucursal integer,
    _id          integer,
    _id_cantidad integer
) returns json
    language plpgsql
as
$$
declare
    _cantidad_actual integer;
begin
    if _id_cantidad is null then
        raise exception 'La cantidad es obligatoria';
    end if;

    select public.eccs_comprobante_venta_info.cantidad
    into _cantidad_actual
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id
      and public.eccs_comprobante_venta_info.activo is true;

    if not found then
        raise exception 'No se encontro la linea activa %', _id;
    end if;

    if _id_cantidad > _cantidad_actual then
        return "pos".fn_carrito_aumentar_cantidad(_id_sucursal, _id, _id_cantidad);
    elsif _id_cantidad < _cantidad_actual then
        return "pos".fn_carrito_disminuir_cantidad(_id_sucursal, _id, _id_cantidad);
    end if;

    raise exception 'La cantidad no cambio (actual: %, recibida: %)', _cantidad_actual, _id_cantidad;
exception
    when others then
        return json_build_object(
            'success', false,
            'mensaje', sqlerrm,
            'sqlstate', sqlstate,
            'data', null
        );
end;
$$;


--======================================================================================================================
-- 5. VENTA: cambiar el tipo de venta
-- pos.fn_update_tipo_venta (la que llama /sistemapos/preventa/update/tipoventa)
-- Cambio: despues de recalcular los precios (paso 5) se recalculan las validaciones de toda la venta (paso 5b),
-- porque el tipo de pedido puede permitir o no el 2 x 1 (Uber, Didi y app movil no) y los precios pueden cambiar.
--======================================================================================================================
CREATE OR REPLACE FUNCTION pos.fn_update_tipo_venta(_id_sucursal integer, _id_venta integer, _tipo_pedido integer)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
DECLARE
    _productos_actualizados INTEGER := 0;
    _id_venta_encontrada BIGINT;
    _validaciones JSON;
BEGIN

    ------------------------------------------------------------------------
    -- 1. Validamos el tipo de pedido
    ------------------------------------------------------------------------

--     IF _tipo_pedido IS NULL OR _tipo_pedido NOT IN (1, 4) THEN
--         RAISE EXCEPTION 'Tipo de pedido no válido. Utiliza 1 Mostrador o 4 Plataforma.';
--     END IF;

    ------------------------------------------------------------------------
    -- 2. Validamos y bloqueamos la venta
    ------------------------------------------------------------------------

    SELECT eccs_comprobante_venta.id
    INTO _id_venta_encontrada
    FROM eccs_comprobante_venta
    WHERE eccs_comprobante_venta.id = _id_venta
      AND eccs_comprobante_venta.id_eccs_sucursal = _id_sucursal
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe la venta % en la sucursal %.',
            _id_venta, _id_sucursal;
    END IF;

    ------------------------------------------------------------------------
    -- 3. Actualizamos el tipo de pedido
    ------------------------------------------------------------------------

    UPDATE eccs_comprobante_venta
    SET id_eccs_tipo_pedido = _tipo_pedido
    WHERE id = _id_venta
      AND id_eccs_sucursal = _id_sucursal;

    ------------------------------------------------------------------------
    -- 4. Obtenemos el precio base del tamaño y sumamos los ingredientes
    ------------------------------------------------------------------------

    WITH totales_detalle AS (
        SELECT
            eccs_venta_produccion_detalle.id_eccs_venta_produccion,
            SUM(
                eccs_venta_produccion_detalle.cantidad *
                eccs_venta_produccion_detalle.precio
            ) AS total_detalle
        FROM eccs_venta_produccion_detalle
        WHERE eccs_venta_produccion_detalle.id_eccs_comprobante_venta = _id_venta
          AND eccs_venta_produccion_detalle.activo IS TRUE
        GROUP BY
            eccs_venta_produccion_detalle.id_eccs_venta_produccion
    ),
    precios_actualizar AS (
        SELECT
            eccs_comprobante_venta_info.id,

            COALESCE(
                CASE
                    WHEN _tipo_pedido = 4
                        THEN eccs_producto_servicio_precios.precio_plataforma
                    ELSE eccs_producto_servicio_precios.precio
                END,
                0
            )
            +
            COALESCE(totales_detalle.total_detalle, 0)
            AS nuevo_precio

        FROM eccs_venta_produccion

        INNER JOIN eccs_comprobante_venta_info
            ON eccs_comprobante_venta_info.id_eccs_venta_produccion =
               eccs_venta_produccion.id

        INNER JOIN eccs_producto_servicio_precios
            ON eccs_producto_servicio_precios.id =
               eccs_venta_produccion.id_producto_precio_tamano

        LEFT JOIN totales_detalle
            ON totales_detalle.id_eccs_venta_produccion =
               eccs_venta_produccion.id

        WHERE eccs_venta_produccion.id_eccs_comprobante_venta = _id_venta
          AND eccs_venta_produccion.activo IS TRUE
          AND eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
          AND eccs_comprobante_venta_info.activo IS TRUE
          -- Las pizzas armadas conservan su precio (mitad mas cara + extras, ya calculado al armarlas):
          -- esta formula (tamano + suma del detalle) las inflaba al sumar las dos mitades.
          AND eccs_comprobante_venta_info.is_armado_pizza IS NOT TRUE
          -- Las lineas de especialidad con precio de 1 sola tampoco se reprecian aqui: su precio (1 sola o 2 x 1)
          -- lo maneja fn_recalcular_validaciones_venta (paso 5b).
          AND NOT EXISTS (
              SELECT 1
              FROM "pos".fn_precios_especialidad(eccs_comprobante_venta_info.id_eccs_producto_servicio_precios)
          )
    )

    ------------------------------------------------------------------------
    -- 5. Actualizamos el precio unitario del producto vendido
    ------------------------------------------------------------------------

    UPDATE eccs_comprobante_venta_info
    SET valor_unitario = precios_actualizar.nuevo_precio
    FROM precios_actualizar
    WHERE eccs_comprobante_venta_info.id = precios_actualizar.id;

    GET DIAGNOSTICS _productos_actualizados = ROW_COUNT;

    ------------------------------------------------------------------------
    -- 5b. Recalculamos las validaciones de toda la venta (2 x 1 segun el tipo de pedido y los precios nuevos)
    ------------------------------------------------------------------------

    _validaciones := "pos".fn_recalcular_validaciones_venta(_id_sucursal, _id_venta);

    ------------------------------------------------------------------------
    -- 6. Respuesta
    ------------------------------------------------------------------------

    RETURN JSON_BUILD_OBJECT(
        'success', TRUE,
        'mensaje', 'Se actualizó el tipo de venta correctamente.',
        'id_venta', _id_venta,
        'tipo_pedido', _tipo_pedido,
        'tipo_venta',
            CASE
                WHEN _tipo_pedido = 1 THEN 'MOSTRADOR'
                WHEN _tipo_pedido = 4 THEN 'PLATAFORMA'
            END,
        'productos_actualizados', _productos_actualizados,
        'validaciones', _validaciones
    );

EXCEPTION
    WHEN OTHERS THEN

        RETURN JSON_BUILD_OBJECT(
            'success', FALSE,
            'mensaje', SQLERRM,
            'sqlstate', SQLSTATE,
            'data', NULL
        );

END;
$function$;


--======================================================================================================================
-- 6. CARRITO: detalle de la venta (lo que dibuja el carrito en preventa)
-- pos.fn_get_data_comprobante_ventas_info
-- Cambio: is_2_x_1_label = true SOLO en la linea que lleva el beneficio del 2 x 1 (la gratis de la pareja o la
-- linea con cantidad 2 o mas): is_prmocion_2_x_1 y descuento mayor a 0. El front muestra la etiqueta "2x1".
--======================================================================================================================
create or replace function  "pos".fn_get_data_comprobante_ventas_info(
    _id_sucursal integer,
    _id integer
) returns json
    language plpgsql
as
$$
declare
	data            json;
	hiddencolumns   text[];
begin

    if _id_sucursal is null then
        raise exception 'No Existe la sucursal. %', _id_sucursal;
    end if;

     if _id < 0 then
        raise exception 'No existe la venta. %', _id;
    end if;

    hiddencolumns := array[
        'id'
    ];

    --==================================================================================================================
    -- elizandro: fecha: 27/05/2026
    -- observacion: devuelve las ventas de cortes abiertos
    --==================================================================================================================
     data := (
        select json_agg(row_to_json(datos))
        from (
            select
                eccs_comprobante_venta_info.id,
                eccs_comprobante_venta_info.is_especialidad,
                eccs_comprobante_venta_info.is_prmocion_2_x_1,
                -- etiqueta 2x1 solo en la linea que lleva el beneficio (la gratis de la pareja o cantidad 2 o mas)
                (eccs_comprobante_venta_info.is_prmocion_2_x_1 is true
                 and coalesce(eccs_comprobante_venta_info.descuento, 0) > 0) as is_2_x_1_label,
                coalesce(eccs_producto_servicio.id_eccs_clasificacion, 0 ) as id_eccs_clasificacion,
                eccs_comprobante_venta_info.producto_descripcion as productos,
                eccs_comprobante_venta_info.cantidad,
                eccs_comprobante_venta_info.tamano,
                --======================================================================================================
                -- ajuste promociones (2x1): precio_unitario ya trae el descuento prorrateado,
                -- asi el front (precio_unitario * cantidad) muestra el importe real de la linea.
                --======================================================================================================
                round(
                    ( (eccs_comprobante_venta_info.cantidad * eccs_comprobante_venta_info.valor_unitario)
                      - coalesce(eccs_comprobante_venta_info.descuento, 0) )
                    / nullif(eccs_comprobante_venta_info.cantidad, 0)
                , 4) as precio_unitario,
                (eccs_comprobante_venta_info.cantidad * eccs_comprobante_venta_info.valor_unitario)
                    - coalesce(eccs_comprobante_venta_info.descuento, 0) as subtotal
            from eccs_comprobante_venta_info
                 left join public.eccs_producto_servicio on eccs_producto_servicio.id = eccs_comprobante_venta_info.id_eccs_producto_servicio
            WHERE
                eccs_comprobante_venta_info.activo is true
                and eccs_comprobante_venta_info.id_eccs_comprobante_venta  = _id
            order by eccs_comprobante_venta_info.id desc
        ) datos
    );

    if data is null then
        raise exception 'la venta no pertenece a esta sucursal. %', _id;
    end if;

    --==================================================================================================================
	-- Creamos la configuracion del Componente que se devolvera
	--==================================================================================================================
    return json_build_object
 	(
        'success',  true,
        'mensaje',  'informacion de la venta',
 	    'data',     data
    );
exception
    when others then
        return json_build_object(
            'success', false,
            'mensaje', sqlerrm,
            'data', null
        );
end;
$$;
