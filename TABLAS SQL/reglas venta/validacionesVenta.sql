--======================================================================================================================
-- Insertar pizza armada en comprobante_venta_info + validaciones de promociones
--
-- Funciones:
--   1. fn_validacion_01_promocion_2_x_1       -> aplica el 2 x 1 (bandera is_aplica_precio_aplica_2_x_1)
--   2. fn_aplicar_validaciones_venta_info     -> orquestador, aqui se agregan las siguientes validaciones
--   3. fn_trg_clasificar_venta_info (trigger) -> llena is_especialidad, is_promocion, is_armado_pizza al insertar
--   4. fn_insertar_en_comprobante_venta_info  -> funcion principal
--
-- Regla 2 x 1 (pizzas armadas):
--   * Cada pizza es una linea con cantidad = 1 (cada una tiene su propia produccion).
--   * Al entrar una pizza con la bandera, se busca otra de la misma venta, mismo tamano y sin pareja.
--     La bandera y el tamano se resuelven con id_eccs_tamano_pizza, asi una especialidad Grande y una
--     pizza armada Grande se pueden emparejar entre si.
--   * Si existe, ambas quedan con is_prmocion_2_x_1 = true y la mas barata recibe descuento = valor_unitario.
--     En empate se descuenta la primera.
--
-- Pendiente:
--   * 02 - Refresco gratis
--   * Recalcular pareja al cancelar/eliminar una pizza ya emparejada
--   * Definir si el 2 x 1 aplica a pedidos de plataforma (Uber, Didi)
--======================================================================================================================


-------------------------------------------------------------------------------
-- VALIDACION 01: promocion 2 x 1
-- Devuelve TRUE si en esta llamada se formo una pareja y se aplico el descuento.
-------------------------------------------------------------------------------
create or replace function "pos".fn_validacion_01_promocion_2_x_1(
    _id_sucursal   integer,
    _id_venta      integer,
    _id_venta_info integer,
    _id_precio     integer
) returns boolean
    language plpgsql
as
$$
DECLARE
    _id_tamano      INTEGER;
    _aplica_2_x_1   BOOLEAN;
    _valor_nueva    NUMERIC;
    _id_pareja      BIGINT;
    _valor_pareja   NUMERIC;
    _id_gratis      BIGINT;
BEGIN
    -- Tamano del precio: las filas de precio de una especialidad apuntan a su tamano con
    -- id_eccs_tamano_pizza; la pizza armada ya usa directamente la fila del tamano.
    SELECT COALESCE(eccs_producto_servicio_precios.id_eccs_tamano_pizza,
                    eccs_producto_servicio_precios.id)
    INTO _id_tamano
    FROM eccs_producto_servicio_precios
    WHERE eccs_producto_servicio_precios.id = _id_precio
      AND eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      AND eccs_producto_servicio_precios.activo IS TRUE;

    IF _id_tamano IS NULL THEN
        RETURN FALSE;
    END IF;

    -- La bandera vive en la fila del tamano
    SELECT eccs_producto_servicio_precios.is_aplica_precio_aplica_2_x_1
    INTO _aplica_2_x_1
    FROM eccs_producto_servicio_precios
    WHERE eccs_producto_servicio_precios.id = _id_tamano
      AND eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      AND eccs_producto_servicio_precios.activo IS TRUE;

    IF NOT COALESCE(_aplica_2_x_1, FALSE) THEN
        RETURN FALSE;
    END IF;

    SELECT eccs_comprobante_venta_info.valor_unitario
    INTO _valor_nueva
    FROM eccs_comprobante_venta_info
    WHERE eccs_comprobante_venta_info.id = _id_venta_info;

    -- Pizza anterior del mismo tamano que todavia no tiene pareja
    SELECT eccs_comprobante_venta_info.id,
           eccs_comprobante_venta_info.valor_unitario
    INTO _id_pareja, _valor_pareja
    FROM eccs_comprobante_venta_info
    WHERE eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
      AND eccs_comprobante_venta_info.id_eccs_producto_servicio_precios IN (
              SELECT eccs_producto_servicio_precios.id
              FROM eccs_producto_servicio_precios
              WHERE eccs_producto_servicio_precios.id = _id_tamano
                 OR eccs_producto_servicio_precios.id_eccs_tamano_pizza = _id_tamano
          )
      AND eccs_comprobante_venta_info.id <> _id_venta_info
      AND eccs_comprobante_venta_info.cantidad = 1
      AND eccs_comprobante_venta_info.id_eccs_estatus = 1
      AND eccs_comprobante_venta_info.activo IS TRUE
      AND eccs_comprobante_venta_info.is_prmocion_2_x_1 IS NOT TRUE
    ORDER BY eccs_comprobante_venta_info.id
    LIMIT 1
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN FALSE;  -- queda esperando su pareja
    END IF;

    -- Se descuenta la mas barata; en empate, la primera
    IF _valor_pareja <= _valor_nueva THEN
        _id_gratis := _id_pareja;
    ELSE
        _id_gratis := _id_venta_info;
    END IF;

    UPDATE eccs_comprobante_venta_info
    SET is_prmocion_2_x_1 = TRUE,
        is_promocion = TRUE,
        descuento = CASE
                        WHEN eccs_comprobante_venta_info.id = _id_gratis
                            THEN eccs_comprobante_venta_info.valor_unitario
                        ELSE 0
                    END
    WHERE eccs_comprobante_venta_info.id IN (_id_venta_info, _id_pareja);

    RETURN TRUE;
END;
$$;


-------------------------------------------------------------------------------
-- ORQUESTADOR: aqui se van agregando las validaciones en orden
-------------------------------------------------------------------------------
create or replace function "pos".fn_aplicar_validaciones_venta_info(
    _id_sucursal   integer,
    _id_venta      integer,
    _id_venta_info integer,
    _id_precio     integer
) returns json
    language plpgsql
as
$$
DECLARE
    _aplico_2_x_1 BOOLEAN := FALSE;
BEGIN
    -- 01 - Promocion 2 x 1
    _aplico_2_x_1 := "pos".fn_validacion_01_promocion_2_x_1(
        _id_sucursal, _id_venta, _id_venta_info, _id_precio
    );

    -- 02 - Refresco gratis (pendiente)
    -- 03 - ...

    RETURN JSON_BUILD_OBJECT(
        'promocion_2_x_1', _aplico_2_x_1
    );
END;
$$;



-------------------------------------------------------------------------------
-- FUNCION PRINCIPAL
-------------------------------------------------------------------------------
create or replace function "pos".fn_insertar_en_comprobante_venta_info(
    _id_sucursal integer,
    _id_venta integer,
    _id_pc integer,
    _tamano integer,
    _id_empleado integer
) returns json
    language plpgsql
as
$$
DECLARE
    _id_venta_produccion        BIGINT;
    _id_venta_info              INT;
    _especialidad1              VARCHAR;
    _especialidad2              VARCHAR;
    _comentario1                VARCHAR;
    _comentario2                VARCHAR := NULL;  -- reservado: comentario de la especialidad 2
    _descripcionTamano          VARCHAR;
    _precio_caja                NUMERIC := 0;
    _precio_ingredientes_extras NUMERIC := 0;
    _precio_total               NUMERIC := 0;
    _numero_detalles            INTEGER := 0;
    _id_pedido                  INTEGER;

    _esp_lado1                  NUMERIC := 0;
    _esp_lado2                  NUMERIC := 0;
    _agregados_lado1            NUMERIC := 0;
    _agregados_lado2            NUMERIC := 0;
    _salsa_orilla               NUMERIC := 0;
    _otros_agregados            NUMERIC := 0;
    _hay_especialidad           BOOLEAN := FALSE;
    _total_lado1                NUMERIC := 0;
    _total_lado2                NUMERIC := 0;

    _validaciones               JSON;
    _descuento                  NUMERIC := 0;
BEGIN

    -------------------------------------------------------------------------
    -- 1. Tipo de pedido de la venta
    -------------------------------------------------------------------------
    SELECT eccs_comprobante_venta.id_eccs_tipo_pedido
    INTO _id_pedido
    FROM eccs_comprobante_venta
    WHERE eccs_comprobante_venta.id = _id_venta
      AND eccs_comprobante_venta.id_eccs_sucursal = _id_sucursal;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No se encontró la venta % en la sucursal %.',
            _id_venta, _id_sucursal;
    END IF;

    -------------------------------------------------------------------------
    -- 2. Descripción del tamaño
    -------------------------------------------------------------------------
    SELECT eccs_producto_servicio_precios.descripcion
    INTO _descripcionTamano
    FROM eccs_producto_servicio_precios
    WHERE eccs_producto_servicio_precios.id = _tamano;

    -------------------------------------------------------------------------
    -- 3. Especialidad 1 (lado izquierdo) y su comentario
    -------------------------------------------------------------------------
    SELECT public.eccs_producto_servicio.descripcion
    INTO _especialidad1
    FROM public.eccs_orden_produccion
    INNER JOIN public.eccs_producto_servicio
        ON public.eccs_producto_servicio.id = public.eccs_orden_produccion.id_eccs_producto
    WHERE public.eccs_orden_produccion.id_eccs_sucursal = _id_sucursal
      AND public.eccs_orden_produccion.id_eccs_comprobante_venta = _id_venta
      AND public.eccs_orden_produccion.id_pc = _id_pc
      AND public.eccs_orden_produccion.id_producto_precio_tamano = _tamano
      AND public.eccs_orden_produccion.id_eccs_lado_pizza = 1
      AND public.eccs_orden_produccion.activo IS TRUE
      AND (public.eccs_orden_produccion.is_especialidad IS TRUE
           OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE)
    ORDER BY public.eccs_orden_produccion.id DESC
    LIMIT 1;

    SELECT public.eccs_orden_produccion.comentario
    INTO _comentario1
    FROM public.eccs_orden_produccion
    WHERE public.eccs_orden_produccion.id_eccs_sucursal = _id_sucursal
      AND public.eccs_orden_produccion.id_eccs_comprobante_venta = _id_venta
      AND public.eccs_orden_produccion.id_pc = _id_pc
      AND public.eccs_orden_produccion.id_producto_precio_tamano = _tamano
      AND public.eccs_orden_produccion.is_especialidad IS TRUE
      AND public.eccs_orden_produccion.activo IS TRUE
    ORDER BY public.eccs_orden_produccion.id DESC
    LIMIT 1;

    -------------------------------------------------------------------------
    -- 4. Especialidad 2 (lado derecho)
    -------------------------------------------------------------------------
    SELECT public.eccs_producto_servicio.descripcion
    INTO _especialidad2
    FROM public.eccs_orden_produccion
    INNER JOIN public.eccs_producto_servicio
        ON public.eccs_producto_servicio.id = public.eccs_orden_produccion.id_eccs_producto
    WHERE public.eccs_orden_produccion.id_eccs_sucursal = _id_sucursal
      AND public.eccs_orden_produccion.id_eccs_comprobante_venta = _id_venta
      AND public.eccs_orden_produccion.id_pc = _id_pc
      AND public.eccs_orden_produccion.id_producto_precio_tamano = _tamano
      AND public.eccs_orden_produccion.id_eccs_lado_pizza = 2
      AND public.eccs_orden_produccion.activo IS TRUE
      AND (public.eccs_orden_produccion.is_especialidad IS TRUE
           OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE)
    ORDER BY public.eccs_orden_produccion.id DESC
    LIMIT 1;

    -------------------------------------------------------------------------
    -- 5. Precio de la caja según tipo de pedido (misma regla que el resumen)
    -------------------------------------------------------------------------
    SELECT
        CASE _id_pedido
            WHEN 1 THEN eccs_producto_servicio_precios.precio
            WHEN 2 THEN eccs_producto_servicio_precios.precio
            WHEN 3 THEN eccs_producto_servicio_precios.precio
            WHEN 4 THEN eccs_producto_servicio_precios.precio_plataforma
            WHEN 5 THEN eccs_producto_servicio_precios.precio
            ELSE 0
        END
    INTO _precio_caja
    FROM eccs_producto_servicio_precios
    WHERE eccs_producto_servicio_precios.id = _tamano;

    -------------------------------------------------------------------------
    -- 6. Especialidades, agregados por lado, salsa/orilla y otros agregados
    -------------------------------------------------------------------------
    SELECT
        COALESCE(MAX(public.eccs_orden_produccion.precio) FILTER (
            WHERE (public.eccs_orden_produccion.is_especialidad IS TRUE
                   OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE)
              AND public.eccs_orden_produccion.id_eccs_lado_pizza = 1), 0),
        COALESCE(MAX(public.eccs_orden_produccion.precio) FILTER (
            WHERE (public.eccs_orden_produccion.is_especialidad IS TRUE
                   OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE)
              AND public.eccs_orden_produccion.id_eccs_lado_pizza = 2), 0),
        COALESCE(SUM(public.eccs_orden_produccion.precio) FILTER (
            WHERE public.eccs_orden_produccion.is_fue_agregado IS TRUE
              AND public.eccs_orden_produccion.is_salsa IS NOT TRUE
              AND public.eccs_orden_produccion.is_orilla IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad_2 IS NOT TRUE
              AND public.eccs_orden_produccion.id_eccs_lado_pizza = 1), 0),
        COALESCE(SUM(public.eccs_orden_produccion.precio) FILTER (
            WHERE public.eccs_orden_produccion.is_fue_agregado IS TRUE
              AND public.eccs_orden_produccion.is_salsa IS NOT TRUE
              AND public.eccs_orden_produccion.is_orilla IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad_2 IS NOT TRUE
              AND public.eccs_orden_produccion.id_eccs_lado_pizza = 2), 0),
        COALESCE(SUM(public.eccs_orden_produccion.precio) FILTER (
            WHERE public.eccs_orden_produccion.is_salsa IS TRUE
               OR public.eccs_orden_produccion.is_orilla IS TRUE), 0),
        COALESCE(SUM(public.eccs_orden_produccion.precio) FILTER (
            WHERE public.eccs_orden_produccion.is_fue_agregado IS TRUE
              AND public.eccs_orden_produccion.is_salsa IS NOT TRUE
              AND public.eccs_orden_produccion.is_orilla IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad IS NOT TRUE
              AND public.eccs_orden_produccion.is_especialidad_2 IS NOT TRUE
              AND COALESCE(public.eccs_orden_produccion.id_eccs_lado_pizza, 0) NOT IN (1, 2)), 0),
        COALESCE(BOOL_OR(public.eccs_orden_produccion.is_especialidad IS TRUE
                         OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE), FALSE)
    INTO _esp_lado1, _esp_lado2, _agregados_lado1, _agregados_lado2,
         _salsa_orilla, _otros_agregados, _hay_especialidad
    FROM public.eccs_orden_produccion
    WHERE public.eccs_orden_produccion.id_eccs_sucursal = _id_sucursal
      AND public.eccs_orden_produccion.id_eccs_comprobante_venta = _id_venta
      AND public.eccs_orden_produccion.id_pc = _id_pc
      AND public.eccs_orden_produccion.id_producto_precio_tamano = _tamano
      AND public.eccs_orden_produccion.activo IS TRUE;

    -------------------------------------------------------------------------
    -- 7. Precio total: lado más caro + salsa/orilla + otros (o caja + agregados)
    -------------------------------------------------------------------------
    _total_lado1 := _esp_lado1 + _agregados_lado1;
    _total_lado2 := _esp_lado2 + _agregados_lado2;

    IF _hay_especialidad THEN
        _precio_total := GREATEST(_total_lado1, _total_lado2) + _salsa_orilla + _otros_agregados;
    ELSE
        _precio_total := COALESCE(_precio_caja, 0)
                         + _agregados_lado1 + _agregados_lado2 + _salsa_orilla + _otros_agregados;
    END IF;

    _precio_ingredientes_extras := _agregados_lado1 + _agregados_lado2 + _salsa_orilla + _otros_agregados;

    -------------------------------------------------------------------------
    -- 8. Cabecera de producción
    -------------------------------------------------------------------------
    INSERT INTO public.eccs_venta_produccion (
        id_eccs_comprobante_venta,
        id_eccs_producto,
        id_eccs_sucursal,
        id_pc,
        cantidad,
        activo,
        id_producto_precio_tamano
    )
    VALUES (
        _id_venta,
        207,
        _id_sucursal,
        _id_pc,
        1.00,
        TRUE,
        _tamano
    )
    RETURNING id INTO _id_venta_produccion;

    -------------------------------------------------------------------------
    -- 9. Detalle comercial de la venta (con comentarios por especialidad)
    --    Se guarda el id del precio/tamano para poder validar promociones.
    -------------------------------------------------------------------------
    INSERT INTO public.eccs_comprobante_venta_info (
        producto_descripcion,
        id_eccs_comprobante_venta,
        id_eccs_empleado,
        cantidad,
        valor_unitario,
        activo,
        id_eccs_estatus,
        id_eccs_venta_produccion,
        id_eccs_producto_servicio,
        id_eccs_producto_servicio_precios,
        tamano,
        comentario_1,
        comentario_2,
        is_especialidad
    )
    VALUES (
        CONCAT_WS(
            ' - ',
            NULLIF(_descripcionTamano, ''),
            NULLIF(_especialidad1, ''),
            NULLIF(_especialidad2, '')
        ),
        _id_venta,
        _id_empleado,
        1,
        _precio_total,
        TRUE,
        1,
        _id_venta_produccion,
        207,
        _tamano,
        _descripcionTamano,
        _comentario1,
        _comentario2,
        _hay_especialidad
    )
    RETURNING id INTO _id_venta_info;

    -------------------------------------------------------------------------
    -- 10. Referencia de producción hacia venta_info
    -------------------------------------------------------------------------
    UPDATE public.eccs_venta_produccion
    SET id_eccs_comprobante_venta_info = _id_venta_info
    WHERE public.eccs_venta_produccion.id = _id_venta_produccion;

    -------------------------------------------------------------------------
    -- 11. Ingredientes y detalles de producción
    -------------------------------------------------------------------------
    INSERT INTO public.eccs_venta_produccion_detalle (
        id_eccs_venta_produccion,
        id_eccs_producto,
        id_eccs_producto_especialidad,
        id_eccs_producto_produccion,
        id_eccs_comprobante_venta,
        cantidad,
        precio,
        costo,
        id_eccs_sucursal,
        activo,
        is_salsa,
        is_orilla,
        id_eccs_lado_pizza,
        is_ingrediente,
        id_pc,
        id_producto_precio_tamano,
        is_fue_agregado
    )
    SELECT
        _id_venta_produccion,
        public.eccs_orden_produccion.id_eccs_producto,
        public.eccs_orden_produccion.id_eccs_producto_especialidad,
        public.eccs_orden_produccion.id_eccs_producto_produccion,
        public.eccs_orden_produccion.id_eccs_comprobante_venta,
        public.eccs_orden_produccion.cantidad,
        public.eccs_orden_produccion.precio,
        public.eccs_orden_produccion.costo,
        public.eccs_orden_produccion.id_eccs_sucursal,
        public.eccs_orden_produccion.activo,
        public.eccs_orden_produccion.is_salsa,
        public.eccs_orden_produccion.is_orilla,
        public.eccs_orden_produccion.id_eccs_lado_pizza,
        public.eccs_orden_produccion.is_ingrediente,
        public.eccs_orden_produccion.id_pc,
        public.eccs_orden_produccion.id_producto_precio_tamano,
        public.eccs_orden_produccion.is_fue_agregado
    FROM public.eccs_orden_produccion
    WHERE public.eccs_orden_produccion.id_eccs_comprobante_venta = _id_venta
      AND public.eccs_orden_produccion.id_eccs_sucursal = _id_sucursal
      AND public.eccs_orden_produccion.id_pc = _id_pc
      AND public.eccs_orden_produccion.id_producto_precio_tamano = _tamano
      AND public.eccs_orden_produccion.activo IS TRUE;

    GET DIAGNOSTICS _numero_detalles = ROW_COUNT;

    -------------------------------------------------------------------------
    -- 12. Validaciones de promociones (2x1, refresco gratis, ...)
    -------------------------------------------------------------------------
    _validaciones := "pos".fn_aplicar_validaciones_venta_info(
        _id_sucursal, _id_venta, _id_venta_info, _tamano
    );

    SELECT COALESCE(eccs_comprobante_venta_info.descuento, 0)
    INTO _descuento
    FROM public.eccs_comprobante_venta_info
    WHERE public.eccs_comprobante_venta_info.id = _id_venta_info;

    -------------------------------------------------------------------------
    -- 13. Respuesta
    -------------------------------------------------------------------------
    RETURN JSON_BUILD_OBJECT(
        'success', TRUE,
        'mensaje', 'Producción, detalle y línea de venta generados correctamente.',
        'id_venta', _id_venta,
        'id_venta_info', _id_venta_info,
        'id_venta_produccion', _id_venta_produccion,
        'tipo_pedido', _id_pedido,
        'precio_caja', _precio_caja,
        'precio_ingredientes', _precio_ingredientes_extras,
        'precio_total', _precio_total,
        'descuento', _descuento,
        'validaciones', _validaciones,
        'comentario_1', _comentario1,
        'comentario_2', _comentario2,
        'detalles_insertados', _numero_detalles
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
$$;


--======================================================================================================================
-- TRIGGER 00: CLASIFICAR LA LINEA AL INSERTARLA
-- Llena los booleanos de eccs_comprobante_venta_info: is_especialidad, is_promocion, is_armado_pizza.
-- Cubre cualquier funcion que inserte en la tabla, sin tocar la app.
--
-- Estructura (para crecer sin romper nada):
--   PASO A) Un clasificador por booleano (fn_clasificar_...). Cada uno recibe la linea y el producto
--           y devuelve TRUE/FALSE. Para agregar un booleano nuevo:
--              1. crear su clasificador (paso A)
--              2. agregar UNA linea en el trigger (paso C, punto 3)
--   PASO B) Funcion del trigger (fn_trg_clasificar_venta_info): carga el producto una sola vez y llama
--           a los clasificadores.
--   PASO C) Trigger BEFORE INSERT que ejecuta la funcion del paso B.
--
-- Rendimiento: una consulta por llave primaria a eccs_producto_servicio por cada linea insertada.
-- Pendiente: id_eccs_promociones (falta definir como se liga la promocion con la linea).
--======================================================================================================================


-------------------------------------------------------------------------------
-- PASO A.1) is_especialidad
-- TRUE si la linea ya venia marcada, si el producto es una especialidad o si es una pizza armada (207)
-- cuya produccion (eccs_orden_produccion) lleva una especialidad activa en algun lado.
-- La cabecera de produccion (eccs_venta_produccion) ya existe cuando se inserta la linea,
-- por eso se puede llegar a la orden de produccion desde _linea.id_eccs_venta_produccion.
-------------------------------------------------------------------------------
create or replace function "pos".fn_clasificar_is_especialidad(
    _linea    public.eccs_comprobante_venta_info,
    _producto public.eccs_producto_servicio
) returns boolean
    language plpgsql
as
$$
DECLARE
    _armado_con_especialidad BOOLEAN := FALSE;
BEGIN
    -- 1. Ya venia marcada o el producto es especialidad
    IF COALESCE(_linea.is_especialidad, FALSE)
       OR COALESCE(_producto.is_especialidad, FALSE) THEN
        RETURN TRUE;
    END IF;

    -- 2. Pizza armada (207): buscar si su produccion lleva especialidad
    IF _linea.id_eccs_producto_servicio = 207
       AND _linea.id_eccs_venta_produccion IS NOT NULL THEN

        SELECT EXISTS (
            SELECT 1
            FROM public.eccs_venta_produccion
            INNER JOIN public.eccs_orden_produccion
                ON public.eccs_orden_produccion.id_eccs_comprobante_venta = public.eccs_venta_produccion.id_eccs_comprobante_venta
               AND public.eccs_orden_produccion.id_eccs_sucursal = public.eccs_venta_produccion.id_eccs_sucursal
               AND public.eccs_orden_produccion.id_pc = public.eccs_venta_produccion.id_pc
               AND public.eccs_orden_produccion.id_producto_precio_tamano = public.eccs_venta_produccion.id_producto_precio_tamano
            WHERE public.eccs_venta_produccion.id = _linea.id_eccs_venta_produccion
              AND public.eccs_orden_produccion.activo IS TRUE
              AND (public.eccs_orden_produccion.is_especialidad IS TRUE
                   OR public.eccs_orden_produccion.is_especialidad_2 IS TRUE)
        )
        INTO _armado_con_especialidad;
    END IF;

    RETURN _armado_con_especialidad;
END;
$$;


-------------------------------------------------------------------------------
-- PASO A.2) is_promocion
-- TRUE si ya venia marcada, si el producto es promocion o si la linea trae una promocion asignada.
-------------------------------------------------------------------------------
create or replace function "pos".fn_clasificar_is_promocion(
    _linea    public.eccs_comprobante_venta_info,
    _producto public.eccs_producto_servicio
) returns boolean
    language plpgsql
as
$$
BEGIN
    RETURN COALESCE(_linea.is_promocion, FALSE)
        OR COALESCE(_producto.is_promocion, FALSE)
        OR _linea.id_eccs_promociones IS NOT NULL;
END;
$$;


-------------------------------------------------------------------------------
-- PASO A.3) is_armado_pizza
-- TRUE si ya venia marcada, si el producto es "arma tu pizza" o si es el producto 207
-- (producto con el que fn_insertar_en_comprobante_venta_info registra la pizza armada).
-------------------------------------------------------------------------------
create or replace function "pos".fn_clasificar_is_armado_pizza(
    _linea    public.eccs_comprobante_venta_info,
    _producto public.eccs_producto_servicio
) returns boolean
    language plpgsql
as
$$
BEGIN
    RETURN COALESCE(_linea.is_armado_pizza, FALSE)
        OR COALESCE(_producto.is_armatupizza, FALSE)
        OR _linea.id_eccs_producto_servicio = 207;
END;
$$;


-- PASO A.n) aqui se agregan los clasificadores de futuros booleanos (mismos parametros y retorno boolean)


-------------------------------------------------------------------------------
-- PASO B) Funcion del trigger
-------------------------------------------------------------------------------
create or replace function "pos".fn_trg_clasificar_venta_info()
    returns trigger
    language plpgsql
as
$$
DECLARE
    _producto public.eccs_producto_servicio%ROWTYPE;
BEGIN
    -- 1. Cargar el producto de la linea una sola vez (si no existe, _producto queda con valores NULL
    --    y los clasificadores lo toleran con COALESCE).
    SELECT *
    INTO _producto
    FROM public.eccs_producto_servicio
    WHERE public.eccs_producto_servicio.id = NEW.id_eccs_producto_servicio;

    -- 2. Cada clasificador decide su booleano usando la linea (NEW) y el producto.
    --    NEW se pasa completo, por eso un clasificador puede revisar cualquier columna de la linea.

    -- 3. Una linea por booleano. Para un booleano nuevo, agregar aqui su asignacion.
    NEW.is_especialidad := "pos".fn_clasificar_is_especialidad(NEW, _producto);
    NEW.is_promocion    := "pos".fn_clasificar_is_promocion(NEW, _producto);
    NEW.is_armado_pizza := "pos".fn_clasificar_is_armado_pizza(NEW, _producto);

    -- 4. Devolver la linea ya clasificada; es la que se inserta.
    RETURN NEW;
END;
$$;


-------------------------------------------------------------------------------
-- PASO C) Trigger: se ejecuta antes de cada INSERT, fila por fila
-- (drop + create para poder volver a correr el script sin error)
-------------------------------------------------------------------------------
drop trigger if exists trg_clasificar_venta_info on public.eccs_comprobante_venta_info;

create trigger trg_clasificar_venta_info
    before insert
    on public.eccs_comprobante_venta_info
    for each row
execute function "pos".fn_trg_clasificar_venta_info();
