-- ECCS - SISTEMA POS - PREVENTA
-- Guarda en eccs_comprobante_venta.codigo_pedido_plataforma el código del pedido de la plataforma
-- (Didi, Uber) o de la app móvil. Usada por: POST /eccs/v1/sistemapos/preventa/update/codigo/pedido
create or replace function "pos".fn_update_codigo_pedido_plataforma(
    _id_venta integer,
    _id_sucursal integer,
    _codigo character varying
) returns json
    language plpgsql
as
$$
declare
    filas integer;
begin

    update public.eccs_comprobante_venta
        set codigo_pedido_plataforma = _codigo
    where
        id = _id_venta
        and id_eccs_sucursal = _id_sucursal;

    get diagnostics filas = row_count;

    if filas = 0 then
        return json_build_object(
            'success', false,
            'mensaje', 'no se encontro la venta (id=' || coalesce(_id_venta::text, 'null')
                       || ', sucursal=' || coalesce(_id_sucursal::text, 'null') || ').'
        );
    end if;

    return json_build_object(
        'success', true,
        'mensaje', 'se actualizo el codigo del pedido.'
    );

exception
    when others then
        return json_build_object(
            'success', false,
            'mensaje', sqlerrm
        );
end;
$$;
