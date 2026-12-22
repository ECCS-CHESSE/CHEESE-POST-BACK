--======================================================================================================================
-- Selector de venta: agregar una ESPECIALIDAD (seleccion de tamano) a la venta
--
-- Funciones:
--   1. fn_get_selector_especialidades -> crea cabecera de produccion, linea de venta y detalle (receta)
--                                         y aplica las validaciones de promociones.
--
-- Flujo:
--   1. Validar entrada, venta, especialidad y precio/tamano
--   2. eccs_venta_produccion          (cabecera, id_pc nulo, cantidad 1)
--   3. eccs_comprobante_venta_info    (linea; los booleanos los llena trg_clasificar_venta_info)
--   4. eccs_venta_produccion          (se enlaza con la linea)
--   5. eccs_venta_produccion_detalle  (ingredientes de eccs_pizza_especialidades, lado 1)
--   6. fn_aplicar_validaciones_venta_info (2 x 1 y las que se agreguen)
--
-- Reglas:
--   * Cada llamada crea una linea nueva con cantidad = 1 (no se suma cantidad).
--   * Si la especialidad no tiene ingredientes activos se regresa error y se hace rollback de todo.
--   * El precio (_precio) se usa tal como llega de la app.
--
-- Depende de: validacionesVenta.sql (fn_aplicar_validaciones_venta_info y trigger trg_clasificar_venta_info)
--======================================================================================================================


create or replace function "pos".fn_get_selector_especialidades(
    _id_producto integer,
    _id_sucursal integer,
    _id_venta integer,
    _id_empleado integer,
    _precio double precision,
    _tamano character varying,
    _producto_descripcion character varying,
    _id_precio bigint
) returns json
    language plpgsql
as
$$
declare
    _Comprobante         public.eccs_comprobante_venta%ROWTYPE;
    _Precio_Cfg          public.eccs_producto_servicio_precios%ROWTYPE;
    _is_especialidad     boolean;
    _id_venta_produccion bigint;
    _id_venta_info       bigint;
    _numero_detalles     integer := 0;
    _validaciones        json;
    _descuento           numeric := 0;
begin
    SET timezone TO 'America/Mexico_City';

    --==================================================================================================================
    -- 1. Validaciones de entrada
    --==================================================================================================================
    if _producto_descripcion is null then
        raise exception 'no se encontro producto revisar. %', _producto_descripcion;
    end if;

    if _tamano is null then
        raise exception 'no se encontro tamaño revisar. %', _tamano;
    end if;

    if _precio is null or _precio = 0.00 then
        raise exception 'No se encontraron precios del producto. Revisar | Precio: %', _precio;
    end if;

    if _id_empleado is null then
        raise exception 'no se encontro empleado revisar su configuracion. %', _id_empleado;
    end if;

    --==================================================================================================================
    -- 2. La venta debe existir y estar activa en la sucursal
    --==================================================================================================================
    select *
    into _Comprobante
    from public.eccs_comprobante_venta
    where public.eccs_comprobante_venta.activo is true
      and public.eccs_comprobante_venta.id_eccs_sucursal = _id_sucursal
      and public.eccs_comprobante_venta.id = _id_venta;

    if not found then
        raise exception 'no se encontro la venta revisar | Venta: % | Sucursal: %', _id_venta, _id_sucursal;
    end if;

    --==================================================================================================================
    -- 3. El producto debe ser una especialidad activa
    --==================================================================================================================
    select public.eccs_producto_servicio.is_especialidad
    into _is_especialidad
    from public.eccs_producto_servicio
    where public.eccs_producto_servicio.id = _id_producto
      and public.eccs_producto_servicio.activo is true;

    if not coalesce(_is_especialidad, false) then
        raise exception 'el producto % no es una especialidad activa', _id_producto;
    end if;

    --==================================================================================================================
    -- 4. El precio/tamaño debe existir, estar activo y pertenecer a esta especialidad
    --==================================================================================================================
    select *
    into _Precio_Cfg
    from public.eccs_producto_servicio_precios
    where public.eccs_producto_servicio_precios.id = _id_precio
      and public.eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      and public.eccs_producto_servicio_precios.activo is true;

    if not found then
        raise exception 'no se encontro la configuracion de precio | Precio id: %', _id_precio;
    end if;

    if _Precio_Cfg.id_eccs_producto_servicio is distinct from _id_producto then
        raise exception 'el precio % no pertenece a la especialidad %', _id_precio, _id_producto;
    end if;

    --==================================================================================================================
    -- 5. Cabecera de produccion (id_pc nulo, cantidad 1)
    --==================================================================================================================
    insert into public.eccs_venta_produccion (
        id_eccs_comprobante_venta,
        id_eccs_producto,
        id_eccs_sucursal,
        id_pc,
        cantidad,
        activo,
        id_producto_precio_tamano
    )
    values (
        _id_venta,
        _id_producto,
        _id_sucursal,
        null,
        1.00,
        true,
        _id_precio::integer
    )
    returning id into _id_venta_produccion;

    --==================================================================================================================
    -- 6. Linea de venta (los booleanos los llena el trigger trg_clasificar_venta_info)
    --==================================================================================================================
    insert into public.eccs_comprobante_venta_info (
        id_eccs_producto_servicio,
        id_eccs_producto_servicio_precios,
        id_eccs_comprobante_venta,
        id_eccs_empleado,
        cantidad,
        valor_unitario,
        tamano,
        producto_descripcion,
        id_eccs_estatus,
        id_eccs_venta_produccion
    )
    values (
        _id_producto,
        _id_precio::integer,
        _id_venta,
        _id_empleado,
        1,
        _precio::numeric,
        _tamano,
        _producto_descripcion,
        1,
        _id_venta_produccion
    )
    returning id into _id_venta_info;

    --==================================================================================================================
    -- 7. Referencia de la cabecera hacia la linea de venta
    --==================================================================================================================
    update public.eccs_venta_produccion
    set id_eccs_comprobante_venta_info = _id_venta_info::integer
    where public.eccs_venta_produccion.id = _id_venta_produccion;

    --==================================================================================================================
    -- 8. Detalle de produccion: ingredientes de la receta de la especialidad (lado 1)
    --==================================================================================================================
    insert into public.eccs_venta_produccion_detalle (
        id_eccs_venta_produccion,
        id_eccs_producto,
        id_eccs_producto_especialidad,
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
    select
        _id_venta_produccion,
        public.eccs_pizza_especialidades.id_eccs_producto,
        public.eccs_pizza_especialidades.id_eccs_producto_especialidad,
        _id_venta,
        public.eccs_pizza_especialidades.cantidad_producto,
        public.eccs_pizza_especialidades.precio_producto,
        public.eccs_pizza_especialidades.costo_producto,
        _id_sucursal,
        true,
        coalesce(public.eccs_producto_servicio.is_salsa, false),
        coalesce(public.eccs_producto_servicio.is_orilla, false),
        1,
        true,
        null,
        _id_precio::integer,
        false
    from public.eccs_pizza_especialidades
    inner join public.eccs_producto_servicio
        on public.eccs_producto_servicio.id = public.eccs_pizza_especialidades.id_eccs_producto
    where public.eccs_pizza_especialidades.id_eccs_producto_especialidad = _id_producto
      and public.eccs_pizza_especialidades.id_eccs_sucursal = _id_sucursal
      and public.eccs_pizza_especialidades.activa is true;

    get diagnostics _numero_detalles = row_count;

    if _numero_detalles = 0 then
        raise exception 'la especialidad % no tiene ingredientes activos en la sucursal %', _id_producto, _id_sucursal;
    end if;

    --==================================================================================================================
    -- 9. Validaciones de promociones (2 x 1 y las que se agreguen en el orquestador)
    --==================================================================================================================
    _validaciones := "pos".fn_aplicar_validaciones_venta_info(
        _id_sucursal,
        _id_venta,
        _id_venta_info::integer,
        _id_precio::integer
    );

    select coalesce(public.eccs_comprobante_venta_info.descuento, 0)
    into _descuento
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    --==================================================================================================================
    -- 10. Respuesta
    --==================================================================================================================
    return json_build_object
           (
            'success', true,
            'mensaje', 'Se Agregó Producto Correctamente.',
            'id_venta_info', _id_venta_info,
            'id_venta_produccion', _id_venta_produccion,
            'detalles_insertados', _numero_detalles,
            'descuento', _descuento,
            'validaciones', _validaciones
           );

exception
    when others then
        return json_build_object
               (
                'success', false,
                'mensaje', sqlerrm,
                'sqlstate', sqlstate,
                'data', null
               );
end;
$$;
