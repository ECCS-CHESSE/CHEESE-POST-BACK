--======================================================================================================================
-- Funciones de alta de ventas
--
-- Indice (estado):
--   1. pos.fn_create_comprobante_venta   crear una venta nueva (cliente, tipo de comprobante y tipo de pedido)
--                                        [listo, falta probar]
--   2. controlventas.fn_create_eccs_cliente   agregar cliente a la venta (POS)     [listo, probado]
--   3. controlventas.fn_get_catalogo_eccs_clientes   busqueda del modal (sin cambios)
--
-- Las funciones se registran aqui tal como estan instaladas en la base, con el cambio que se les haga.
--======================================================================================================================


--======================================================================================================================
-- 1. VENTAS: crear una venta nueva
-- pos.fn_create_comprobante_venta (la que llama VentasQuery.getCrearVenta)
--
-- Problema: el tipo de comprobante se elegia con "limit 1" sin "order by". La sucursal 17 tenia dos tipos de
-- comprobante activos (id 2, con API Key y URL de Rigel, e id 3, sin API Key, "original" con URL localhost), asi que
-- segun el orden fisico de la tabla una venta tomaba el 2 y la siguiente el 3. La del 3 no se podia timbrar:
-- "La API Key no esta configurada".
--
-- Cambio: "order by id" para que la eleccion sea siempre la misma.
-- Datos: el tipo 3 se dejo inactivo y la venta 985 (sin timbrar) se paso al tipo 2 (misma serie 01HAC).
--
-- Pendiente: el cliente predeterminado (paso 2) tambien usa "limit 1" y no filtra por sucursal.
--======================================================================================================================
CREATE OR REPLACE FUNCTION pos.fn_create_comprobante_venta(_id_eccs_sucursal integer, _id_eccs_cliente integer, _id_eccs_empleado integer, _id_eccs_tipo_pedido integer)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
--=================================================================
-- Autor: Elizandro
-- Fecha: 13/04/2026
-- Descripción: genera un comprobante de venta nuevo
--=================================================================
declare
    _id_nuevo                  integer;  -- id del registro insertado
    _id_eccs_tipo_comprobante  integer;  -- id comprobante de la sucursal
begin
    SET TIME ZONE 'America/Mexico_City';
    --=============================================================
    -- Validación 1: Verificar sucursal y domicilio
    --=============================================================
    select id into _id_eccs_sucursal
    from eccs_sucursal
    where id = _id_eccs_sucursal
    limit 1;

    -- IF: validamos el domicilio
    if _id_eccs_sucursal is null then
        raise exception 'No hay Sucursal seleccionada %', _id_eccs_sucursal;
    end if;
    --=============================================================
    -- Validación 2: cliente seleccionado
    --=============================================================
    if _id_eccs_cliente > -1 then
        select id
        into _id_eccs_cliente
        from eccs_cliente
        where
            activo is true
            and id = _id_eccs_cliente
        limit 1;
    else
        select id
        into _id_eccs_cliente
        from eccs_cliente
        where
            activo is true
            and predeterminado is true
        limit 1;
    end if;

    -- IF: validamos
    if _id_eccs_cliente is null then
        raise exception 'No hay cliente seleccionado %', _id_eccs_cliente;
    end if;
    --=============================================================
    -- Validación 3: Obtencion de comprobante
    -- ORDER BY: si la sucursal tuviera mas de un comprobante activo, siempre se toma el mismo (el de menor id)
    --=============================================================
    select id into _id_eccs_tipo_comprobante
    from eccs_tipo_comprobante
    where activo is true
        and id_eccs_sucursal = _id_eccs_sucursal
    order by id
    limit 1;
    -- IF: validamos
    if _id_eccs_tipo_comprobante is null then
        raise exception 'No se encontro comprobante configurado %', _id_eccs_tipo_comprobante;
    end if;
    --=============================================================
    -- Inserción: Agregar detalle al comprobante
    --=============================================================
    insert into eccs_comprobante_venta (
        id_eccs_cliente,
        folio,
        id_eccs_estatus,
        id_eccs_moneda,
        id_eccs_empleado,
        id_eccs_sucursal,
        id_eccs_tipo_comprobante,
        id_eccs_tipo_pedido
    ) values (
        _id_eccs_cliente,
        0,
        10,
        1,
        _id_eccs_empleado,
        _id_eccs_sucursal,
        _id_eccs_tipo_comprobante,
        _id_eccs_tipo_pedido
    ) returning id into _id_nuevo;
    --=============================================================
    -- Respuesta: Retornar resultado exitoso con ID generado
    --=============================================================
    return json_build_object(
            'success', true,
            'mensaje', 'se creó la venta correctamente',
            'id', _id_nuevo);
end;
$function$;


--======================================================================================================================
-- 2. VENTAS: agregar cliente a la venta desde el POS ("Agregar cliente")
-- controlventas.fn_create_eccs_cliente (la que llama ClientesQuery.getCrearCliente)
--
-- Problema: buscaba con "nombre ilike '%nombre%'" (texto contenido): un nombre vacio coincidia con cualquier cliente,
-- "ANA" encontraba a "MARIANA", los acentos y espacios dobles no coincidian (se creaba un cliente casi igual),
-- podia ligar un cliente inactivo y no excluia al cliente predeterminado.
--
-- Cambio: se reutiliza al cliente por NOMBRE EXACTO normalizado (sin espacios de mas ni mayusculas), global (sin
-- sucursal ni telefono), igual que facturacion.fn_create_eccs_cliente. No se toca al predeterminado, no se
-- sobrescriben datos de un cliente existente (solo se completa el telefono si no tenia) y un telefono repetido con
-- otro nombre crea un cliente nuevo. Si dos altas ocurren al mismo tiempo se reutiliza el que quedo.
-- La firma y la forma de la respuesta se conservan; se agregan accion e id_cliente.
--
-- Estado: [listo, probado].
--======================================================================================================================
CREATE OR REPLACE FUNCTION controlventas.fn_create_eccs_cliente(_id integer, _idsucursal integer, _idempleado integer, _nombre character varying, _telefono bigint)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
declare
    _id_cliente     integer;
    _id_venta       integer;
    _nombre_limpio  varchar;
    _activo         boolean;
    _accion         varchar;
begin
    --=============================================================
    -- Validación 1: nombre obligatorio (sin espacios de mas)
    --=============================================================
    _nombre_limpio := btrim(regexp_replace(coalesce(_nombre, ''), '\s+', ' ', 'g'));

    if _nombre_limpio = '' then
        raise exception 'El nombre del cliente es obligatorio.';
    end if;

    --=============================================================
    -- Validación 2: la venta debe existir y tener un estatus permitido
    --=============================================================
    select id into _id_venta
    from eccs_comprobante_venta
    where id = _id
      and id_eccs_estatus in (1, 10, 11, 12, 13)
      and activo is true;

    if _id_venta is null then
        raise exception 'No es posible agregar al cliente, revisar que este en estatus correcto la venta. %', _id;
    end if;

    --=============================================================
    -- Validación 3: buscar al cliente por nombre exacto (global, sin sucursal ni telefono).
    -- Nunca se toca al cliente predeterminado (el generico de mostrador).
    --=============================================================
    select id, activo
    into _id_cliente, _activo
    from eccs_cliente
    where lower(btrim(regexp_replace(nombre, '\s+', ' ', 'g'))) = lower(_nombre_limpio)
      and predeterminado is not true
    order by (activo is true) desc, id
    limit 1;

    if _id_cliente is not null and _activo is not true then
        raise exception 'El cliente "%" existe pero esta inactivo. Activalo desde el catalogo de clientes.', _nombre_limpio;
    end if;

    --=============================================================
    -- Alta: solo si no existe. Si otra sesion lo crea al mismo tiempo, se reutiliza el que quedo.
    --=============================================================
    if _id_cliente is null then
        begin
            insert into eccs_cliente
                (
                 nombre,
                 id_eccs_empleado,
                 id_eccs_sucursal,
                 telefono
                )
            values (
                    _nombre_limpio,
                    _idempleado,
                    _idsucursal,
                    _telefono
                   ) returning id into _id_cliente;

            _accion := 'CREADO';
        exception
            when unique_violation then
                select id into _id_cliente
                from eccs_cliente
                where lower(btrim(regexp_replace(nombre, '\s+', ' ', 'g'))) = lower(_nombre_limpio)
                order by id
                limit 1;

                if _id_cliente is null then
                    raise;
                end if;

                _accion := 'REUTILIZADO';
        end;
    else
        _accion := 'REUTILIZADO';

        -- Solo se completa el telefono si el cliente no tenia; no se pisan sus demas datos
        if _telefono is not null then
            update eccs_cliente
            set telefono = _telefono
            where id = _id_cliente
              and telefono is null;
        end if;
    end if;

    --=============================================================
    -- Ligar el cliente a la venta
    --=============================================================
    update eccs_comprobante_venta
    set id_eccs_cliente = _id_cliente
    where id = _id_venta;

    --=============================================================
    -- Respuesta: Retornar resultado exitoso con ID generado
    --=============================================================
    return json_build_object(
            'success', true,
            'mensaje', case when _accion = 'CREADO'
                            then 'Se agregó cliente correctamente.'
                            else 'Se asoció el cliente existente correctamente.' end,
            'accion', _accion,
            'id', _id_venta,
            'id_cliente', _id_cliente,
            'nombre', _nombre_limpio
    );
end;
$function$;

--======================================================================================================================
-- 3. VENTAS: catalogo de clientes del modal "Agregar cliente" (sin cambios)
-- controlventas.fn_get_catalogo_eccs_clientes (la que llama ClientesQuery.getBusquedaCliente)
-- Busca por nombre o telefono (texto contenido) entre todos los clientes activos, sin filtrar por sucursal.
--======================================================================================================================
CREATE OR REPLACE FUNCTION controlventas.fn_get_catalogo_eccs_clientes(_descripcion character varying)
 RETURNS json
 LANGUAGE plpgsql
AS $function$
declare
	data            json;
	hiddencolumns   text[];
begin

    SET timezone TO 'America/Mexico_City';
    IF coalesce(trim(_descripcion), '') = '' THEN
        RAISE EXCEPTION 'No se ingresaron datos del cliente.';
    END IF;
    --==================================================================================================================
    -- elizandro: fecha: 27/05/2026
    -- observacion: devuelve clientes para seleccionar en sistema pos
    --==================================================================================================================
     data := (
        select json_agg(row_to_json(datos))
        from (
           select
                eccs_cliente.id,
                eccs_cliente.telefono,
                eccs_cliente.nombre AS descripcion
            from eccs_cliente
            where
                eccs_cliente.activo is true
                -- filtro nombre | rfc | codigo
                AND (
                    eccs_cliente.nombre  ILIKE '%' || _descripcion || '%'
                OR eccs_cliente.telefono::varchar ILIKE '%' || _descripcion || '%'
                )
            order by
                nombre
        ) datos
    );

    hiddencolumns := array[
        'id'
    ];
    --==================================================================================================================
	-- Creamos la configuracion del Componente que se devolvera
	--==================================================================================================================
    return json_build_object
 	(
        'success',  true,
        'mensaje',  'clientes disponibles',
 	    'data',     data,
 	    'hiddencolumns', hiddencolumns
 	);
end;
$function$;
