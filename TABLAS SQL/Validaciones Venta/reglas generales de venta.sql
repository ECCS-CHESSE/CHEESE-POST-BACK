--======================================================================================================================
-- Reglas generales de venta
--======================================================================================================================

-------------------------------------------------------------------------------
-- HELPER: fn_resolver_tamano_precio
-- Devuelve el id de la fila de TAMANO (45 Mediana, 46 Grande, 47 ExtraGrande, 48 Familiar, ...)
-- que corresponde a un precio.
--   * Fila de precio de una especialidad -> apunta a su tamano con id_eccs_tamano_pizza.
--   * Fila de tamano (pizza armada)       -> id_eccs_tamano_pizza es nulo, el tamano es ella misma.
-- Devuelve NULL si el precio no existe, esta inactivo o es de otra sucursal.
-------------------------------------------------------------------------------
create or replace function "pos".fn_resolver_tamano_precio(
    _id_precio   integer,
    _id_sucursal integer
) returns integer
    language sql
    stable
as
$$
    select coalesce(public.eccs_producto_servicio_precios.id_eccs_tamano_pizza,
                    public.eccs_producto_servicio_precios.id)::integer
    from public.eccs_producto_servicio_precios
    where public.eccs_producto_servicio_precios.id = _id_precio
      and public.eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      and public.eccs_producto_servicio_precios.activo is true;
$$;

-------------------------------------------------------------------------------
-- VALIDACION 01 - 2 x 1 : VALIDAR
-- Solo lee, no escribe. Devuelve el id de la linea que seria pareja de _id_venta_info,
-- o NULL si no hay pareja (la linea queda esperando) o si el 2 x 1 no aplica.
--
-- NO usa FOR UPDATE (una funcion STABLE no lo permite). El bloqueo contra dos inserciones
-- simultaneas en la misma venta lo pone el orquestador con pg_advisory_xact_lock.
-------------------------------------------------------------------------------
create or replace function "pos".fn_regla_01_2_x_1_validar(
    _id_sucursal   integer,
    _id_venta      integer,
    _id_venta_info integer,
    _id_precio     integer
) returns bigint
    language plpgsql
    stable
as
$$
declare
    _id_tamano    integer;
    _aplica_2_x_1 boolean;
    _id_pareja    bigint;
begin
    -- 0. El tipo de pedido de la venta debe permitir el 2 x 1 (Uber, Didi y app movil no)
    if not "pos".fn_tipo_pedido_aplica_2_x_1(_id_venta) then
        return null;
    end if;

    -- 1. Tamano del precio (45 Mediana, 46 Grande, ...)
    _id_tamano := "pos".fn_resolver_tamano_precio(_id_precio, _id_sucursal);

    if _id_tamano is null then
        return null;
    end if;

    -- 2. La bandera vive en la fila del tamano
    select public.eccs_producto_servicio_precios.is_aplica_precio_aplica_2_x_1
    into _aplica_2_x_1
    from public.eccs_producto_servicio_precios
    where public.eccs_producto_servicio_precios.id = _id_tamano
      and public.eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      and public.eccs_producto_servicio_precios.activo is true;

    if not coalesce(_aplica_2_x_1, false) then
        return null;
    end if;

    -- 3. La linea nueva debe poder entrar al 2 x 1:
    --    de esta venta, activa, cantidad 1 y todavia sin pareja
    perform 1
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info
      and public.eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
      and public.eccs_comprobante_venta_info.cantidad = 1
      and public.eccs_comprobante_venta_info.id_eccs_estatus = 1
      and public.eccs_comprobante_venta_info.activo is true
      and public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is not true
      and public.eccs_comprobante_venta_info.id_pareja_2_x_1 is null;

    if not found then
        return null;
    end if;

    -- 4. Primera linea disponible de la venta, del mismo tamano
    select public.eccs_comprobante_venta_info.id
    into _id_pareja
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
      and public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios in (
              select public.eccs_producto_servicio_precios.id
              from public.eccs_producto_servicio_precios
              where public.eccs_producto_servicio_precios.id = _id_tamano
                 or public.eccs_producto_servicio_precios.id_eccs_tamano_pizza = _id_tamano
          )
      and public.eccs_comprobante_venta_info.id <> _id_venta_info
      and public.eccs_comprobante_venta_info.cantidad = 1
      and public.eccs_comprobante_venta_info.id_eccs_estatus = 1
      and public.eccs_comprobante_venta_info.activo is true
      and public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is not true
      and public.eccs_comprobante_venta_info.id_pareja_2_x_1 is null
    order by public.eccs_comprobante_venta_info.id
    limit 1;

    return _id_pareja;   -- NULL si no hay pareja
end;
$$;

-------------------------------------------------------------------------------
-- VALIDACION 01 - 2 x 1 : APLICAR
-- Forma la pareja entre _id_venta_info (linea nueva) y _id_pareja (la que devolvio validar).
-- Las dos lineas quedan con is_prmocion_2_x_1 = true e id_pareja_2_x_1 cruzado.
-- Las lineas de especialidad (fn_precios_especialidad) suben de su precio de 1 sola a su precio 2 x 1.
-- La mas barata recibe descuento = valor_unitario; en empate se descuenta la de menor id.
-- No toca is_promocion (ese booleano es para promociones de producto).
-- Devuelve TRUE si formo la pareja; si alguna de las dos lineas ya no esta disponible
-- lanza excepcion para que el llamador haga rollback.
-------------------------------------------------------------------------------
create or replace function "pos".fn_regla_01_2_x_1_aplicar(
    _id_venta_info integer,
    _id_pareja     bigint
) returns boolean
    language plpgsql
as
$$
declare
    _valor_nueva  numeric;
    _valor_pareja numeric;
    _id_gratis    bigint;
    _filas        integer;
begin
    -- 0. Las lineas de especialidad pasan de su precio de 1 sola a su precio 2 x 1
    --    (las que no manejan precio de 1 sola, como la pizza armada, conservan su precio)
    update public.eccs_comprobante_venta_info
    set valor_unitario = (
            select precio_2_x_1
            from "pos".fn_precios_especialidad(public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios)
        )
    where public.eccs_comprobante_venta_info.id in (_id_venta_info, _id_pareja)
      and exists (
            select 1
            from "pos".fn_precios_especialidad(public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios)
        );

    -- 1. Valores de las dos lineas
    select public.eccs_comprobante_venta_info.valor_unitario
    into _valor_nueva
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    select public.eccs_comprobante_venta_info.valor_unitario
    into _valor_pareja
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_pareja;

    if _valor_nueva is null or _valor_pareja is null then
        raise exception 'regla 01 2x1: no se encontro la linea % o la pareja %', _id_venta_info, _id_pareja;
    end if;

    -- 2. Se descuenta la mas barata; en empate, la de menor id
    if _valor_pareja < _valor_nueva
       or (_valor_pareja = _valor_nueva and _id_pareja < _id_venta_info) then
        _id_gratis := _id_pareja;
    else
        _id_gratis := _id_venta_info;
    end if;

    -- 3. Un solo UPDATE para las dos lineas (solo si ninguna tiene ya pareja)
    update public.eccs_comprobante_venta_info
    set is_prmocion_2_x_1 = true,
        id_pareja_2_x_1 = case
                              when public.eccs_comprobante_venta_info.id = _id_venta_info then _id_pareja
                              else _id_venta_info
                          end,
        descuento = case
                        when public.eccs_comprobante_venta_info.id = _id_gratis
                            then public.eccs_comprobante_venta_info.valor_unitario
                        else 0
                    end
    where public.eccs_comprobante_venta_info.id in (_id_venta_info, _id_pareja)
      and public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is not true
      and public.eccs_comprobante_venta_info.id_pareja_2_x_1 is null;

    get diagnostics _filas = row_count;

    -- 4. Si no se actualizaron las dos, otra sesion se adelanto
    if _filas <> 2 then
        raise exception 'regla 01 2x1: la linea % o la pareja % ya no estan disponibles', _id_venta_info, _id_pareja;
    end if;

    return true;
end;
$$;

-------------------------------------------------------------------------------
-- VALIDACION 01 - 2 x 1 : REVERTIR
-- Deshace el 2 x 1 de _id_venta_info (cancelacion, eliminacion o cambio de cantidad).
--   * Limpia la linea: is_prmocion_2_x_1 = false, id_pareja_2_x_1 = null, descuento = 0.
--   * Si tenia pareja, limpia tambien a la pareja (queda libre, como una pizza nueva).
--   * Las lineas de especialidad (fn_precios_especialidad) vuelven a su precio de 1 sola.
-- Devuelve el id de la pareja que quedo libre, o NULL si no tenia pareja.
-- NO vuelve a emparejar: eso lo hace el orquestador despues de dar de baja la linea,
-- para que la linea cancelada no pueda emparejarse otra vez.
-------------------------------------------------------------------------------
create or replace function "pos".fn_regla_01_2_x_1_revertir(
    _id_venta_info integer
) returns bigint
    language plpgsql
as
$$
declare
    _id_pareja bigint;
begin
    -- 1. Pareja actual de la linea (si la tiene)
    select public.eccs_comprobante_venta_info.id_pareja_2_x_1
    into _id_pareja
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    -- 2. Limpiar la linea y su pareja en un solo UPDATE
    --    (cubre tambien una linea con 2 x 1 propio y sin pareja, como cantidad 2).
    --    Las lineas de especialidad vuelven a su precio de 1 sola; las demas conservan su precio.
    update public.eccs_comprobante_venta_info
    set is_prmocion_2_x_1 = false,
        id_pareja_2_x_1 = null,
        descuento = 0,
        valor_unitario = coalesce(
            (select precio_1_sola
             from "pos".fn_precios_especialidad(public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios)),
            public.eccs_comprobante_venta_info.valor_unitario
        )
    where public.eccs_comprobante_venta_info.id in (_id_venta_info, coalesce(_id_pareja, _id_venta_info))
      and (public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is true
           or public.eccs_comprobante_venta_info.id_pareja_2_x_1 is not null);

    return _id_pareja;
end;
$$;

-------------------------------------------------------------------------------
-- ORQUESTADOR: APLICAR
-- Unico punto de entrada de las reglas al agregar una linea (lo llaman el selector de
-- especialidades y la pizza armada). Las reglas se ejecutan en orden:
--   01 - 2 x 1
--   02 - Refresco gratis (pendiente)
--   03 - reservada
-- Mantiene la misma firma y la llave 'promocion_2_x_1' de la version anterior.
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
declare
    _id_pareja_2_x_1 bigint;
    _aplico_2_x_1    boolean := false;
    _descuento       numeric := 0;
begin
    -- Un solo proceso a la vez por venta (se libera al terminar la transaccion).
    -- 1001 = espacio de bloqueo de las validaciones de venta.
    perform pg_advisory_xact_lock(1001, _id_venta);

    -- 01 - Promocion 2 x 1
    _id_pareja_2_x_1 := "pos".fn_regla_01_2_x_1_validar(
        _id_sucursal, _id_venta, _id_venta_info, _id_precio
    );

    if _id_pareja_2_x_1 is not null then
        _aplico_2_x_1 := "pos".fn_regla_01_2_x_1_aplicar(_id_venta_info, _id_pareja_2_x_1);
    end if;

    -- 02 - Refresco gratis (pendiente)
    -- 03 - ...

    -- Descuento final de la linea despues de aplicar las reglas
    select coalesce(public.eccs_comprobante_venta_info.descuento, 0)
    into _descuento
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    return json_build_object(
        'promocion_2_x_1', _aplico_2_x_1,
        'id_pareja_2_x_1', _id_pareja_2_x_1,
        'descuento', _descuento
    );
end;
$$;


-------------------------------------------------------------------------------
-- ORQUESTADOR: REVERTIR
-- Se llama cuando una linea se cancela, se elimina o cambia su cantidad.
-- IMPORTANTE: llamarla DESPUES de dar de baja la linea (activo = false o cancelada),
-- para que no se pueda emparejar otra vez con la pareja que queda libre.
-- Por cada regla: revertir y volver a evaluar lo que quedo libre.
-------------------------------------------------------------------------------
create or replace function "pos".fn_revertir_validaciones_venta_info(
    _id_sucursal   integer,
    _id_venta      integer,
    _id_venta_info integer
) returns json
    language plpgsql
as
$$
declare
    _id_libre        bigint;
    _id_precio_libre integer;
    _id_nueva_pareja bigint;
    _reemparejo      boolean := false;
begin
    perform pg_advisory_xact_lock(1001, _id_venta);

    -- 01 - 2 x 1: se limpia la linea y su pareja
    _id_libre := "pos".fn_regla_01_2_x_1_revertir(_id_venta_info);

    -- La pareja que quedo libre busca otra pizza del mismo tamano
    if _id_libre is not null then
        select public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios
        into _id_precio_libre
        from public.eccs_comprobante_venta_info
        where public.eccs_comprobante_venta_info.id = _id_libre;

        _id_nueva_pareja := "pos".fn_regla_01_2_x_1_validar(
            _id_sucursal, _id_venta, _id_libre::integer, _id_precio_libre
        );

        if _id_nueva_pareja is not null then
            _reemparejo := "pos".fn_regla_01_2_x_1_aplicar(_id_libre::integer, _id_nueva_pareja);
        end if;
    end if;

    -- 02 - Refresco gratis (pendiente)

    return json_build_object(
        'linea_liberada_2_x_1', _id_libre,
        'reemparejo_2_x_1', _reemparejo,
        'id_nueva_pareja_2_x_1', _id_nueva_pareja
    );
end;
$$;

-------------------------------------------------------------------------------
-- VALIDACION 01 - 2 x 1 : DESCUENTO POR CANTIDAD (calculo puro)
-- Una linea con cantidad N descuenta floor(N / 2) unidades: 1->0, 2->1, 3->1, 4->2, 5->2 ...
-- No lee ni escribe tablas.
-------------------------------------------------------------------------------
create or replace function "pos".fn_regla_01_2_x_1_descuento_por_cantidad(
    _cantidad       integer,
    _valor_unitario numeric
) returns numeric
    language sql
    immutable
as
$$
    select (greatest(coalesce(_cantidad, 0), 0) / 2) * coalesce(_valor_unitario, 0);
$$;

-------------------------------------------------------------------------------
-- VALIDACION 01 - 2 x 1 : APLICAR POR CANTIDAD
-- Para una linea con cantidad 2 o mas: si su tamano tiene 2 x 1, la marca y le pone
-- descuento = floor(cantidad / 2) x valor_unitario. La linea se descuenta a si misma (sin pareja).
-- Lineas de especialidad (fn_precios_especialidad): valor_unitario pasa al precio 2 x 1 y la pizza que sobra
-- en una cantidad impar paga su precio de 1 sola (cantidad 3 = un par + una sola).
-- Devuelve TRUE si aplico el descuento; FALSE si la cantidad es menor a 2 o el tamano no tiene 2 x 1.
-- No limpia marcas anteriores: el llamador debe revertir antes (fn_revertir_validaciones_venta_info).
-------------------------------------------------------------------------------
create or replace function "pos".fn_regla_01_2_x_1_por_cantidad_aplicar(
    _id_sucursal   integer,
    _id_venta_info integer
) returns boolean
    language plpgsql
as
$$
declare
    _cantidad       integer;
    _valor_unitario numeric;
    _id_precio      integer;
    _id_pareja      bigint;
    _id_tamano      integer;
    _aplica_2_x_1   boolean;
    _id_venta       integer;
    _precio_1_sola  numeric;
    _precio_2_x_1   numeric;
begin
    -- 1. Datos de la linea
    select public.eccs_comprobante_venta_info.cantidad,
           public.eccs_comprobante_venta_info.valor_unitario,
           public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios,
           public.eccs_comprobante_venta_info.id_pareja_2_x_1,
           public.eccs_comprobante_venta_info.id_eccs_comprobante_venta
    into _cantidad, _valor_unitario, _id_precio, _id_pareja, _id_venta
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info
      and public.eccs_comprobante_venta_info.activo is true;

    if not found then
        raise exception 'regla 01 2x1 por cantidad: no se encontro la linea activa %', _id_venta_info;
    end if;

    -- 2. Una linea con pareja no se descuenta por cantidad (hay que revertir primero)
    if _id_pareja is not null then
        raise exception 'regla 01 2x1 por cantidad: la linea % tiene pareja %, revertir antes de aplicar', _id_venta_info, _id_pareja;
    end if;

    -- 3. Con menos de 2 unidades no hay nada que descontar
    if _cantidad < 2 then
        return false;
    end if;

    -- 3b. El tipo de pedido de la venta debe permitir el 2 x 1 (Uber, Didi y app movil no)
    if not "pos".fn_tipo_pedido_aplica_2_x_1(_id_venta) then
        return false;
    end if;

    -- 4. El tamano de la linea debe tener la bandera de 2 x 1
    _id_tamano := "pos".fn_resolver_tamano_precio(_id_precio, _id_sucursal);

    if _id_tamano is null then
        return false;
    end if;

    select public.eccs_producto_servicio_precios.is_aplica_precio_aplica_2_x_1
    into _aplica_2_x_1
    from public.eccs_producto_servicio_precios
    where public.eccs_producto_servicio_precios.id = _id_tamano
      and public.eccs_producto_servicio_precios.id_eccs_sucursal = _id_sucursal
      and public.eccs_producto_servicio_precios.activo is true;

    if not coalesce(_aplica_2_x_1, false) then
        return false;
    end if;

    -- 5. Lineas de especialidad (fila con precio de 1 sola): cada par paga una vez el precio 2 x 1 y la
    --    pizza que sobra (cantidad impar) paga su precio de 1 sola.
    --    valor_unitario = precio 2 x 1; descuento = cantidad x precio 2 x 1 - lo que se paga.
    select precio_1_sola, precio_2_x_1
    into _precio_1_sola, _precio_2_x_1
    from "pos".fn_precios_especialidad(_id_precio);

    if found then
        update public.eccs_comprobante_venta_info
        set is_prmocion_2_x_1 = true,
            valor_unitario = _precio_2_x_1,
            descuento = _cantidad * _precio_2_x_1
                        - ((_cantidad / 2) * _precio_2_x_1 + (_cantidad % 2) * _precio_1_sola)
        where public.eccs_comprobante_venta_info.id = _id_venta_info;

        return true;
    end if;

    -- 5b. Otras lineas (sin precio de 1 sola): descuento = floor(cantidad / 2) x valor_unitario
    update public.eccs_comprobante_venta_info
    set is_prmocion_2_x_1 = true,
        descuento = "pos".fn_regla_01_2_x_1_descuento_por_cantidad(_cantidad, _valor_unitario)
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    return true;
end;
$$;

-------------------------------------------------------------------------------
-- ORQUESTADOR: APLICAR POR CAMBIO DE CANTIDAD
-- Se llama cuando una linea cambia de cantidad (botones + y - del carrito), DESPUES de
-- fn_revertir_validaciones_venta_info. Aplica en orden las reglas que dependen de la cantidad:
--   01 - 2 x 1 por cantidad
--   02 - Refresco gratis (pendiente)
--   03 - reservada
-------------------------------------------------------------------------------
create or replace function "pos".fn_aplicar_validaciones_cantidad_venta_info(
    _id_sucursal   integer,
    _id_venta      integer,
    _id_venta_info integer
) returns json
    language plpgsql
as
$$
declare
    _aplico_2_x_1 boolean := false;
    _descuento    numeric := 0;
begin
    -- Un solo proceso a la vez por venta (mismo espacio de bloqueo que los demas orquestadores)
    perform pg_advisory_xact_lock(1001, _id_venta);

    -- 01 - Promocion 2 x 1 por cantidad
    _aplico_2_x_1 := "pos".fn_regla_01_2_x_1_por_cantidad_aplicar(_id_sucursal, _id_venta_info);

    -- 02 - Refresco gratis (pendiente)
    -- 03 - ...

    -- Descuento final de la linea despues de aplicar las reglas
    select coalesce(public.eccs_comprobante_venta_info.descuento, 0)
    into _descuento
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id = _id_venta_info;

    return json_build_object(
        'promocion_2_x_1', _aplico_2_x_1,
        'descuento', _descuento
    );
end;
$$;

-------------------------------------------------------------------------------
-- HELPER: fn_tipo_pedido_aplica_2_x_1
-- Indica si el tipo de pedido de la venta permite el 2 x 1 (eccs_tipo_pedido.is_aplica_2_x_1).
-- Uber, Didi y la app movil (is_plataforma = true) no llevan 2 x 1.
-- Devuelve FALSE si la venta no existe.
-- Lo llaman las reglas del 2 x 1 (por pareja y por cantidad) antes de hacer cualquier cosa.
-------------------------------------------------------------------------------
create or replace function "pos".fn_tipo_pedido_aplica_2_x_1(
    _id_venta integer
) returns boolean
    language sql
    stable
as
$$
    select coalesce(
        (select public.eccs_tipo_pedido.is_aplica_2_x_1
         from public.eccs_comprobante_venta
         inner join public.eccs_tipo_pedido
             on public.eccs_tipo_pedido.id = public.eccs_comprobante_venta.id_eccs_tipo_pedido
         where public.eccs_comprobante_venta.id = _id_venta),
        false
    );
$$;

-------------------------------------------------------------------------------
-- RECALCULAR TODAS LAS VALIDACIONES DE UNA VENTA
-- Se usa cuando cambia algo que afecta a toda la venta (por ejemplo el tipo de venta o los precios).
--   1. Limpia el 2 x 1 de todas las lineas de la venta (marcas, parejas y descuento).
--   2. Vuelve a evaluar cada linea activa en orden de id, como si se hubieran agregado una por una:
--        cantidad 1  -> fn_aplicar_validaciones_venta_info (empareja)
--        cantidad 2+ -> fn_aplicar_validaciones_cantidad_venta_info (descuento por cantidad)
-- No tiene bloque EXCEPTION: si algo falla, el error sube al llamador para que haga rollback de todo.
-------------------------------------------------------------------------------
create or replace function "pos".fn_recalcular_validaciones_venta(
    _id_sucursal integer,
    _id_venta    integer
) returns json
    language plpgsql
as
$$
declare
    _linea            record;
    _evaluadas        integer := 0;
    _con_2_x_1        integer := 0;
begin
    -- Un solo proceso a la vez por venta
    perform pg_advisory_xact_lock(1001, _id_venta);

    -- 1. Limpiar el 2 x 1 de toda la venta. Las lineas de especialidad que lo tenian vuelven a su
    --    precio de 1 sola (el 2 x 1 se lo vuelve a subir al emparejarlas o por cantidad).
    update public.eccs_comprobante_venta_info
    set is_prmocion_2_x_1 = false,
        id_pareja_2_x_1 = null,
        descuento = 0,
        valor_unitario = coalesce(
            (select precio_1_sola
             from "pos".fn_precios_especialidad(public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios)),
            public.eccs_comprobante_venta_info.valor_unitario
        )
    where public.eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
      and (public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is true
           or public.eccs_comprobante_venta_info.id_pareja_2_x_1 is not null);

    -- 2. Volver a evaluar cada linea activa en orden de id
    for _linea in
        select public.eccs_comprobante_venta_info.id,
               public.eccs_comprobante_venta_info.cantidad,
               public.eccs_comprobante_venta_info.id_eccs_producto_servicio_precios
        from public.eccs_comprobante_venta_info
        where public.eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
          and public.eccs_comprobante_venta_info.activo is true
          and public.eccs_comprobante_venta_info.id_eccs_estatus = 1
        order by public.eccs_comprobante_venta_info.id
    loop
        _evaluadas := _evaluadas + 1;

        if _linea.cantidad = 1 then
            perform "pos".fn_aplicar_validaciones_venta_info(
                _id_sucursal, _id_venta, _linea.id::integer, _linea.id_eccs_producto_servicio_precios
            );
        else
            perform "pos".fn_aplicar_validaciones_cantidad_venta_info(
                _id_sucursal, _id_venta, _linea.id::integer
            );
        end if;
    end loop;

    -- 3. Cuantas lineas quedaron con 2 x 1
    select count(*)
    into _con_2_x_1
    from public.eccs_comprobante_venta_info
    where public.eccs_comprobante_venta_info.id_eccs_comprobante_venta = _id_venta
      and public.eccs_comprobante_venta_info.activo is true
      and public.eccs_comprobante_venta_info.is_prmocion_2_x_1 is true;

    return json_build_object(
        'lineas_evaluadas', _evaluadas,
        'lineas_con_2_x_1', _con_2_x_1
    );
end;
$$;

-------------------------------------------------------------------------------
-- HELPER: fn_precios_especialidad
-- Precios de una fila de precio de ESPECIALIDAD (eccs_producto_servicio_precios):
--   precio_1_sola -> precio_1_sola_selector: lo que cuesta la pizza cuando se vende sola (precio del tamano)
--   precio_2_x_1  -> precio:                 lo que cuesta cada pizza cuando entra al 2 x 1
-- Devuelve CERO filas si la fila no maneja precio de 1 sola (precio_1_sola_selector en 0 o nulo), por ejemplo
-- las filas de tamano o las lineas de pizza armada. Esas lineas no cambian de precio con el 2 x 1.
-------------------------------------------------------------------------------
create or replace function "pos".fn_precios_especialidad(
    _id_precio integer
) returns table (
    precio_1_sola numeric,
    precio_2_x_1  numeric
)
    language sql
    stable
as
$$
    select public.eccs_producto_servicio_precios.precio_1_sola_selector,
           public.eccs_producto_servicio_precios.precio
    from public.eccs_producto_servicio_precios
    where public.eccs_producto_servicio_precios.id = _id_precio
      and public.eccs_producto_servicio_precios.activo is true
      and coalesce(public.eccs_producto_servicio_precios.precio_1_sola_selector, 0) > 0
      and coalesce(public.eccs_producto_servicio_precios.precio, 0) > 0;
$$;
