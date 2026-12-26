-- auto-generated definition
create table eccs_estatus
(
    id          bigserial
        primary key,
    descripcion varchar(50) not null,
    icon        text,
    modulo      varchar(50),
    orden       varchar(50),
    activo      boolean default true
);


3,CANCELADA,,,,true
11,PENDIENTE - SYNC,,,,true
12,SYNC - BD,,,,true
13,SYNCRONIZADA,,,,true
2,SUSPENDIDA,,,,true
21,CERRADO,,,,true
26,ERROR DEL PAC,,,,true
10,EDICION,,,,true
8,PAGADA,,,,true
1,ACTIVO,,,,true
20,ABIERTO,,,,true
7,POR PAGAR,,,,true


create table eccs_empleado
(
    id               serial
        primary key,
    nombre           varchar(100)        not null,
    apellidop        varchar(100),
    apellidom        varchar(100),
    correo_personal  varchar(45),
    rfc              varchar(25),
    fecharegistro    timestamp default now(),
    nivelacceso      integer   default 1,
    activo           boolean   default true,
    id_eccs_sucursal integer   default 1 not null
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    id_eccs_estatus  integer   default 1 not null
        constraint id_eccs_estatus_fkey
            references eccs_estatus,
    id_eccs_empleado integer
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    nip              varchar
);


-- auto-generated definition
create table eccs_tipo_comprobante
(
    id                       serial
        primary key,
    id_eccs_modulo           integer
        constraint eccs_modulo_fkey
            references eccs_modulo,
    descripcion              varchar,
    serie                    varchar,
    folio_inicial            integer default 1     not null,
    folio_anterior           integer default 0     not null,
    folio_final              integer default 99999 not null,
    razonsocial              varchar,
    rfc                      varchar,
    cp                       varchar,
    numerocertificado        varchar,
    id_sat_regimenfiscalcfdi integer
        references sat_regimenfiscalcfdi
        constraint sat_regimenfiscalcfdi_fkey1
            references sat_regimenfiscalcfdi,
    id_sat_usocfdi           integer
        references sat_usocfdi
        constraint sat_usocfdi_fkey1
            references sat_usocfdi,
    passkey                  varchar,
    archivokey               text,
    certificadocert          text,
    produccion               boolean default true,
    activo                   boolean default true,
    id_eccs_empleado         integer
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    id_eccs_sucursal         integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    apikey                   varchar,
    usuario                  varchar,
    imagen                   bytea,
    url_rigel                varchar
);

create table eccs_tipo_pedido
(
    id                   serial
        primary key,
    descripcion          varchar,
    id_eccs_sucursal     integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    activo               boolean default true,
    id_eccs_plataforma   integer,
    subtitulo            varchar,
    icono                text,
    codigo               varchar,
    is_preventa          boolean default false,
    is_mostrador         boolean default false,
    is_telefono          boolean default false,
    is_pasan_por_ellas   boolean default false,
    is_plataforma        boolean default false,
    is_aplicacion        boolean default false,
    imagen_url           varchar,
    is_uber              boolean default false,
    is_didi              boolean default false,
    is_aplicacion_chesse boolean default false
);
-- valores para saber tipo de venta o pdido 
12,MOSTRADOR,17,true,1,Venta en mostrador,pi pi-shop,,true,true,false,false,false,false,,false,false,false
13,TELEFONO,17,true,2,Venta para envío,pi pi-phone,,true,false,true,false,false,false,,false,false,false
14,PASAN POR ELLAS,17,true,3,Cliente recoge,pi pi-clock,,true,false,false,true,false,false,,false,false,false
160,UBER EATS,17,true,4,PEDIDOS DE UBER,pi pi-phone,"",false,false,false,false,true,false,plataformas/ed9aced4-73c4-49a8-aa3e-7c474825ffb8.webp,true,false,false
159,DIDI FOOD,17,true,4,PEDIDOS DE DIDI,pi pi-phone,"",false,false,false,false,true,false,plataformas/ea1102d5-7b11-4231-bcaf-b9c48c3787e9.webp,false,true,false
161,APLICACION CHEESE APP,17,true,4,VENTA EN APP,pi pi-shop,,true,false,false,false,true,false,plataformas/fe8f7556-3db1-4d10-99f5-d00bee05bdae.webp,false,false,true


-- auto-generated definition
create table eccs_cortes
(
    id                     bigserial
        primary key,
    id_eccs_corte_tipo     integer not null
        constraint id_eccs_corte_tipo_fkey
            references eccs_corte_tipo,
    fecha_creacion         timestamp default now(),
    fecha_apertura         timestamp default now(),
    fecha_cerro            timestamp,
    serie_corte            varchar
        unique,
    id_eccs_sucursal       integer not null
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    id_eccs_estatus        integer not null
        constraint id_eccs_estatus_fkey
            references eccs_estatus,
    id_eccs_empleado       integer not null
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    monto_apertura         numeric(8, 4),
    activo                 boolean   default true,
    id_eccs_empleado_cerro integer
        constraint id_eccs_empleado_cerro_fkey
            references eccs_empleado,
    id_eccs_caja_mostrador integer
        constraint id_eccs_cajas_mostrador_fkey
            references eccs_cajas_mostrador
);





-- auto-generated definition
create table eccs_cortes_info
(
    id                        bigserial
        primary key,
    fecha_creacion            timestamp default now(),
    id_eccs_corte             integer not null
        constraint id_eccs_corte_fkey
            references eccs_cortes,
    id_eccs_comprobante_venta integer not null
        constraint id_eccs_comprobante_venta_fkey
            references eccs_comprobante_venta,
    id_eccs_empleado          integer not null
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    activo                    boolean   default true,
    orden                     integer,
    caja                      varchar,
    unique (id_eccs_corte, id_eccs_comprobante_venta)
);

create table sat_forma_pago
(
    id          serial
        primary key,
    codigo      varchar,
    descripcion varchar,
    activo      boolean default true
);

1,01,Efectivo,true
2,02,Cheque nominativo,true
3,03,Transferencia electrónica de fondos,true
4,04,Tarjeta de crédito,true
5,05,Monedero electrónico,true
6,06,Dinero electrónico,true
7,08,Vales de despensa,true
8,12,Dación en pago,true
9,13,Pago por subrogación,true
10,14,Pago por consignación,true
11,15,Condonación,true
12,17,Compensación,true
13,23,Novación,true
14,24,Confusión,true
15,25,Remisión de deuda,true
16,26,Prescripción o caducidad,true
17,27,A satisfacción del acreedor,true
19,29,Tarjeta de servicios,true
20,30,Aplicación de anticipos,true
21,31,Intermediario pagos,true
22,99,Por definir,true
99,-1,Efectivo Y Tarjeta,true
18,28,Tarjeta,true


-- auto-generated definition
create table eccs_comprobante_venta
(
    id                                    bigserial
        primary key,
    id_eccs_sucursal                      integer   default 1
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    id_eccs_tipo_comprobante              integer             not null
        constraint eccs_tipo_comprobante_fkey
            references eccs_tipo_comprobante,
    fecha_creacion                        timestamp default now(),
    folio                                 bigint              not null,
    uuid                                  varchar,
    fecha_timbrado                        timestamp,
    id_eccs_estatus                       integer   default 1 not null
        constraint id_eccs_estatus_fkey
            references eccs_estatus,
    id_eccs_moneda                        integer   default 1 not null
        constraint id_eccs_moneda_venta_fkey
            references eccs_moneda,
    id_eccs_empleado                      integer             not null
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    id_sat_comprobantes                   integer   default 1 not null
        constraint id_sat_comprobantes_fkey
            references sat_comprobantes,
    id_sat_forma_pago                     integer   default 1 not null
        constraint id_sat_forma_pago_fkey
            references sat_forma_pago,
    id_sat_metodo_pago                    integer   default 1
        constraint id_sat_metodo_pago_fkey
            references sat_metodo_pago,
    id_eccs_aplicacion                    integer   default 1
        constraint id_eccs_aplicacion_fkey
            references eccs_aplicacion,
    id_sat_exportacion                    integer   default 1
        constraint fk_sat_exportacion
            references sat_exportacion,
    sellocfd                              varchar,
    sellosat                              varchar,
    cadena_certificado_sat                varchar,
    activo                                boolean   default true,
    id_eccs_tipo_pedido                   integer   default 1 not null
        constraint fk_id_eccs_tipo_pedido
            references eccs_tipo_pedido,
    id_eccs_cliente                       integer
        constraint id_eccs_cliente_fkey
            references eccs_cliente,
    espec_orden                           varchar   default '-'::character varying,
    id_eccs_equivalencia                  integer
        constraint fk_eccs_equivalencias
            references eccs_equivalencias,
    xml_cfdi                              text,
    id_eccs_cliente_domicilio             integer
        constraint id_eccs_empleado_domicilio_fkey
            references eccs_cliente_domicilio,
    motivo_cancelacion                    varchar,
    is_producto_cancelacion_fue_elaborado boolean   default false,
    id_eccs_empleado_cancelo              integer
        constraint id_eccs_empleado_cancelo_fkey
            references eccs_empleado,
    fecha_cancelacion                     timestamp,
    codigo_pedido_plataforma              varchar,
    nombre_cliente_plataforma             varchar,
    cliente_telefono_plataforma           bigint,
    fecha_entrega                         timestamp,
    is_ya_pasaron_por_ella                boolean   default false
);

-- auto-generated definition
create table eccs_cliente
(
    id                       bigserial
        constraint id_cliente_pkey
            primary key,
    fecha_creacion           timestamp default now(),
    nombre                   varchar
        constraint uq_eccs_cliente_nombre
            unique,
    telefono                 bigint,
    rfc                      varchar
        constraint uq_eccs_cliente_rfc
            unique,
    correo                   varchar,
    id_sat_usocfdi           integer   default 3
        constraint fk_id_sat_usocfdi
            references sat_usocfdi,
    id_sat_regimenfiscalcfdi integer   default 11
        references sat_regimenfiscalcfdi
        constraint sat_regimenfiscalcfdi_fkey1
            references sat_regimenfiscalcfdi,
    id_eccs_estatus          integer   default 1
        constraint id_eccs_estatus_fkey
            references eccs_estatus,
    id_eccs_tipo_cliente     integer   default 1
        constraint id_tipo_fkey
            references eccs_tipo_cliente,
    id_eccs_empleado         integer
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    id_eccs_sucursal         integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    activo                   boolean   default true,
    predeterminado           boolean   default false,
    is_ya_facturo            boolean   default false,
    codigo_postal            varchar,
    constraint fk_cliente_campos_son_unicos
        unique (id, rfc)
);

-- auto-generated definition
create table eccs_cliente_domicilio
(
    id               bigserial
        primary key,
    id_eccs_cliente  integer not null
        constraint eccs_cliente_fk
            references eccs_cliente,
    lada             varchar default '+ 52'::character varying,
    telefono         varchar(20),
    calle            varchar not null,
    cp               varchar,
    id_estatus       integer default 1
        references eccs_estatus,
    predeterminado   boolean default false,
    activo           boolean default true,
    id_eccs_empleado integer
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    id_eccs_sucursal integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    fraccionamiento  varchar,
    referencia       varchar,
    entrecalles      varchar
);

-- auto-generated definition
-- auto-generated definition
create table eccs_comprobante_venta_info
(
    id                                bigserial
        primary key,
    id_eccs_comprobante_venta         bigint                     not null
        constraint fk_id_eccs_comprobante_venta
            references eccs_comprobante_venta,
    id_eccs_empleado                  integer                    not null
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    fecha_agrego                      timestamp     default now(),
    id_eccs_producto_servicio         integer,
    cantidad                          integer       default 1    not null,
    valor_unitario                    numeric       default 0.00 not null,
    descuento                         numeric(8, 4) default 0.00 not null,
    observaciones                     varchar,
    activo                            boolean       default true,
    id_eccs_estatus                   integer
        constraint fk_id_eccs_estatus
            references eccs_estatus,
    producto_descripcion              varchar,
    tamano                            varchar,
    id_eccs_venta_produccion          bigint
        references eccs_venta_produccion,
    id_eccs_producto_servicio_precios integer
        constraint id_eccs_producto_servicio_precios_fkey
            references eccs_producto_servicio_precios,
    comentario_1                      varchar,
    comentario_2                      varchar,
    is_prmocion_2_x_1                 boolean       default false,
    id_eccs_promociones               integer
        constraint id_eccs_promociones_fkey
            references eccs_promociones,
    is_especialidad                   boolean       default false,
    is_promocion                      boolean       default false,
    is_armado_pizza                   boolean       default false
);

-- esta tabla podremos actualizar id_eccs_caja_producto  - para contabilizar la caja 

-- auto-generated definition
create table eccs_comprobante_pagos
(
    id                        bigserial
        primary key,
    id_eccs_comprobante_venta bigint                     not null
        constraint fk_id_eccs_comprobante_venta
            references eccs_comprobante_venta,
    id_eccs_empleado          integer                    not null
        constraint id_eccs_empleado_fkey
            references eccs_empleado,
    id_sat_forma_pago         integer       default 1
        constraint id_sat_forma_pago_fkey
            references sat_forma_pago,
    fecha_agrego              timestamp     default now(),
    importe                   numeric       default 0.00 not null,
    impuesto                  numeric(8, 4) default 0.00 not null,
    observaciones             varchar,
    comentarios               varchar,
    activo                    boolean       default true,
    monto_pagado              numeric(12, 2),
    cambio_devuelto           numeric(12, 2),
    id_eccs_cupon             integer
        constraint id_eccs_comprobante_pagos_cupon_fkey
            references eccs_comprobante_pagos_cupon
);


create table eccs_clasificacion_producto_servicio
(
    id                      bigserial
        primary key,
    descripcion             varchar,
    fecha_creacion          date    default now(),
    id_eccs_tipo            integer default 1
        constraint id_eccs_tipo_producto_servicio_fkey
            references eccs_tipo_producto_servicio,
    id_eccs_estatus         integer default 1
        references eccs_estatus,
    activa                  boolean default true,
    id_eccs_sucursal        integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    id_eccs_aplicacion      integer
        constraint id_eccs_aplicacion_fkey
            references eccs_aplicacion,
    is_mostrar_preventa_pos boolean default false,
    pos_orden               varchar,
    is_arma_tu_pizza        boolean default false,
    is_especialidad         boolean default false,
    is_ingrediente          boolean default false,
    codigo                  varchar,
    is_salsa                boolean default false,
    is_pizza                boolean default false
);

--- las pizzas son   21 y 56 en este caso 
21,ARMA TU PIZZA,2026-04-01,1,1,true,17,1,true,2,true,false,false,ARMY,false,false
42,ADICIONALES,2026-11-04,1,1,true,17,1,true,3,false,false,false,,false,false
20,REFRESCOS,2026-04-01,1,1,true,17,1,true,4,false,false,false,,false,false
18,EXTRAS,2026-07-04,1,1,true,17,1,true,5,false,false,false,,false,false
43,ADEREZOS,2026-11-10,1,1,true,17,1,false,"",false,false,false,,false,false
50,INGREDIENTES,2026-11-10,1,1,true,17,1,false,,false,false,true,,false,false
55,PROMOCIONES,2026-12-05,1,1,true,17,1,true,6,false,false,false,PROMOS,false,false
54,SALSA,2026-12-05,1,1,true,17,1,false,"",false,false,false,SALSA,true,false
57,ORILLAS DE QUESO,2026-12-08,1,1,true,17,1,false,"",false,false,false,ORILLAS,false,false
56,ESPECIALIDAD,2026-04-01,1,1,true,17,1,true,"",false,true,false,"",false,false


-- auto-generated definition
create table eccs_producto_servicio
(
    id                                bigserial
        primary key,
    descripcion                       varchar,
    id_eccs_tipo                      integer default 1
        constraint id_eccs_tipo_producto_servicio_fkey
            references eccs_tipo_producto_servicio,
    id_eccs_clasificacion             integer default 1
        constraint id_eccs_clasificacion_producto_servicio_fkey
            references eccs_clasificacion_producto_servicio,
    activo                            boolean default true,
    id_eccs_sucursal                  integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    is_especialidad                   boolean default false,
    is_promocion                      boolean default false,
    is_produccion                     boolean default false,
    is_ingrediente                    boolean default false,
    is_aplica_extra_ingrediente       boolean default false,
    is_usa_sabor                      boolean default false,
    tamano                            varchar,
    is_aplica_promo_refresco_personal boolean default false,
    is_es_cocina                      boolean default false,
    is_aplica_promo_refresco_grande   boolean default false,
    is_usa_caja                       boolean default false,
    is_es_compuesto                   boolean default false,
    id_tamano_caja                    integer
        constraint id_eccs_caja_pizza_fkey
            references eccs_caja_pizza,
    is_orilla                         boolean default false,
    is_salsa                          boolean default false,
    is_armatupizza                    boolean default false,
    is_salsa_armatupizza              boolean default false,
    imagen_url                        varchar,
    codigo                            varchar,
    codigo_sat                        varchar,
    is_pizza_tamano                   boolean default false,
    is_refresco                       boolean default false
);

289,West,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/530a8b41-9b17-4ce5-aae0-0c63d361ace6.webp,West,50192100,true,false
368,Fanta De Naranja,1,20,true,17,false,false,false,false,false,false,2 lt,false,false,false,false,false,,false,false,false,false,productos/54ceedd3-8463-4e7a-8d64-5187ada128ee.webp,FANTANAR,50192100,false,false
321,Coca Cola Sin Azucar,1,20,true,17,false,false,false,false,false,false,600 ML,false,false,false,false,false,,false,false,false,false,productos/07f7b91c-b5e4-4aeb-b77d-ce4cfc81f183.webp,COCACOLASIN,50192100,false,false
330,Orilla de Queso,1,57,true,17,false,false,false,false,false,false,ORILLA,false,true,false,false,false,,false,false,false,false,,"",50192100,false,false
331,Orilla de Queso con Parmesano,1,57,true,17,false,false,false,false,false,false,ORILLA,false,true,false,false,false,,false,false,false,false,,"",50192100,false,false
329,Orilla de Choriqueso,1,57,true,17,false,false,false,false,false,false,ORILLA,false,true,false,false,false,,false,false,false,false,,"",50192100,false,false
231,Carne de Res,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
234,Champiñones,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
235,Chorizo,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
238,Frijoles,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
232,Cebolla,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
233,Cebolla Morada,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
229,Camarón,1,50,true,17,false,false,false,true,false,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
228,Bufalo,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
230,Carne al Pastor,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
227,Boneless,1,50,true,17,false,false,false,true,false,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
236,Cilantro,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
225,Aceitunas,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,aceit,50192100,false,false
226,Atún,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
237,Extra Queso,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
264,BBQ Chicken,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,true,productos/fe6ca351-158a-4b07-87be-7f21c5d84968.webp,BBQChicken,50192100,true,false
265,Beef,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/c8e28047-11e3-46f1-9be2-76f06cc8c934.webp,Beef,50192100,true,false
275,Country,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/32a68914-1a67-417c-86b3-052a8c592d07.webp,Country,50192100,true,false
276,Hawai,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/b4d200ea-6f52-43ba-83fb-7793efcf4559.webp,Hawai,50192100,true,false
281,Norteña,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/e776ba0a-37c8-4d86-8237-567d77f0eca9.webp,Norteña,50192100,true,false
294,Papas Gajo,1,42,true,17,false,false,false,false,false,false,orden,false,true,false,true,false,17,false,false,false,false,productos/32b84abb-2084-46a8-9d38-d6a56535079f.webp,PPG,50192100,false,false
332,Orilla de Queso con Parmesano,1,57,true,17,false,false,false,false,false,false,Mediana,false,false,false,false,false,,true,false,false,false,,,50192100,false,false
243,Peperoni,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
240,Jalapeño,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
242,Jitomate,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
244,Pimieto Verde,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
245,Piña,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
239,Granos de Elote,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
241,Jamón,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
246,Pollo Asado,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
269,California,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/4f46dedf-4901-4b80-a185-ebf91e4f7b4f.webp,California,50192100,true,false
272,Caribeña,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/6d6a492c-d79b-4d66-8d7c-8fd6dbc2001a.webp,Caribeña,50192100,true,false
273,Chicago,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/1218456a-0d28-43de-8d86-ec2d9909ec25.webp,Chicago,50192100,true,false
277,King Pizza,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/42c99431-5b58-47bf-b109-36af1939bc19.webp,King Pizza,50192100,true,false
279,Meat,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/14fe990e-afc4-4d06-8366-47dd3077ea71.webp,Meat,50192100,true,false
280,Mexicana,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/a4fa4553-af43-4285-b9ba-32d23e3fd00a.webp,Mexicana,50192100,true,false
283,Peperoni,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/8264f2ff-0c6a-4dc0-b5fa-95048e79de84.webp,Peperoni,50192100,true,false
284,Ranchera,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/6174182a-63ce-4f09-8885-a5086cc5965d.webp,Ranchera,50192100,true,false
285,Tradicional,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/90aede95-2ef4-4bc9-9dee-05dca45a3220.webp,Tradicional,50192100,true,false
286,Vegetariana,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/84715cd3-2eee-4314-b424-05ceb9a6a9ed.webp,Vegetariana,50192100,true,false
324,Papas Francesas,1,42,true,17,false,false,false,false,false,false,orden,false,true,false,true,false,17,false,false,false,false,productos/67bafb1f-0277-4012-a597-c5d29b4ee85f.webp,PPF,50192100,false,false
287,Veracruzana,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/d0be3237-4d77-46ae-a348-f0953b5e8a98.webp,Veracruzana,50192100,true,false
251,Salsa BBQ,1,50,true,17,false,false,false,true,false,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
250,Salsa,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
247,Salami,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
249,Salchicha Viena,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
274,Costeña,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/43c480fe-f6b7-4100-bd7f-a0975b110758.webp,Costeña,50192100,true,false
248,Salchicha Italiana,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
253,Tocino,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
252,Salsa Mexicana,1,50,true,17,false,false,false,true,true,false,,false,false,false,false,false,,false,false,false,false,,,50192100,false,false
317,MANGO-HABANERO,1,54,true,17,false,false,false,false,false,false,,false,false,false,false,false,,false,true,false,false,,SAL-006,50192100,false,false
316,LIMON PIMIENTA,1,54,true,17,false,false,false,false,false,false,,false,false,false,false,false,,false,true,false,false,,SAL-005,50192100,false,false
315,HABANERO,1,54,true,17,false,false,false,false,false,false,,false,false,false,false,false,,false,true,false,false,,SAL-004,50192100,false,false
313,BBQ-HABANERO,1,54,true,17,false,false,false,false,false,false,,false,false,false,false,false,,false,true,false,false,,SAL-002,50192100,false,false
254,Aderezo Ranch,1,43,true,17,false,false,false,false,false,false,50 ml,false,false,false,false,false,,false,false,false,false,,AR50ML,50192100,false,false
278,Manhattan,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/2a7c7cf4-0bb0-4221-a7e5-f2eea9da7ac8.webp,Manhattan,50192100,true,false
292,Dedos de Queso,1,42,true,17,false,false,false,false,false,false,orden,false,true,false,true,false,17,false,false,false,false,productos/ba226489-bed8-4184-8bf7-4988f0683b29.webp,DDSQ,50192100,false,false
296,Pepsi,1,20,true,17,false,false,false,false,false,false,1.5L,false,false,false,false,false,,false,false,false,false,productos/22fcb421-c39a-40e8-9f87-e2417554a9f2.webp,PEP1.5L,50192100,false,true
295,Pepsi,1,20,true,17,false,false,false,false,false,false,400 ml,false,false,false,false,false,,false,false,false,false,productos/ebaf0db8-2d1c-4759-8d1f-3d93e5280a35.webp,PEP400,50192100,false,true
319,Cannelloni de Cajeta,1,18,true,17,false,false,false,false,false,false,PIEZA,false,true,false,true,false,17,false,false,false,false,productos/f551db7f-76b4-4c59-9ada-aaebb0709411.webp,CANN,50192100,false,false
367,Fanta De Naranja,1,20,true,17,false,false,false,false,false,false,600 ml,false,false,false,false,false,,false,false,false,false,productos/3185a752-a8b6-4d7e-a9cd-f51bb7d41718.webp,FANTANAR,50192100,false,false
365,Fanta De Fresa,1,20,true,17,false,false,false,false,false,false,600 ml,false,false,false,false,false,,false,false,false,false,productos/300e3914-fdc9-4489-96dc-8df72ebd0e0b.webp,FANTAFRESA,50192100,false,false
366,Fanta De Fresa,1,20,true,17,false,false,false,false,false,false,2 lt,false,false,false,false,false,,false,false,false,false,productos/19682daf-9bd6-4836-a5a9-b32180b75197.webp,FANTAFRESA2LT,50192100,false,false
364,Delaware,1,20,true,17,false,false,false,false,false,false,600 ml,false,false,false,false,false,,false,false,false,false,productos/030b90af-2ed1-499b-8728-4e4e2694696a.webp,Delaw600,50192100,false,false
362,Coca Cola Light,1,20,true,17,false,false,false,false,false,false,600 ml,false,false,false,false,false,,false,false,false,false,productos/22ca309c-97a2-445b-bd64-6dde3512a0d5.webp,COCACOLA600,50192100,false,false
363,Coca Cola Light,1,20,true,17,false,false,false,false,false,false,2 lt,false,false,false,false,false,,false,false,false,false,productos/dd960773-10ee-4c18-bdd2-7eff25c48c98.webp,COCACOLA2lt,50192100,false,false
360,Coca Cola Clásica,1,20,true,17,false,false,false,false,false,false,2 lt,false,false,false,false,false,,false,false,false,false,productos/ba1841e8-8814-44ae-9099-55a8a81b3376.webp,COCACOLA2lt,50192100,false,false
297,BUFALO,1,54,true,17,false,false,false,false,false,false,,false,false,false,false,false,,false,true,false,false,,SAL-001,50192100,true,false
320,Coca Cola Clásica,1,20,true,17,false,false,false,false,false,false,600 ML,false,false,false,false,false,,false,false,false,false,productos/dfebdcdf-3bcf-4c1e-b63e-fdf16ce33901.webp,COCACOLA,50192100,false,false
358,Sobre chimichurri,1,43,true,17,false,false,false,false,false,false,40 gr,false,false,false,false,false,,false,false,false,false,,CHIMIBOLSA,50192100,false,false
361,Agua Mineral,1,20,true,17,false,false,false,false,false,false,600 ml,false,false,false,false,false,,false,false,false,false,productos/fc4f057e-8e7c-4175-9db3-b5d7703e4028.webp,AGUAM,50192100,false,false
359,Agua Ciel,1,20,true,17,false,false,false,false,false,false,1 lt,false,false,false,false,false,,false,false,false,false,productos/e752ada0-3c7c-4054-a264-bf3b24fb4a1b.webp,AGUAC,50192100,false,false
288,Veracruzana con Camarón,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,true,productos/65a26f5e-13c7-4198-b543-7c92f21a9d3e.webp,VeracruzanaC,50192100,true,false
271,Cancún,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/33ed4fbc-e17e-4db4-8521-63df5a89d4e5.webp,Cancún,50192100,true,false
357,Chimi Botella,1,43,true,17,false,false,false,false,false,false,250gr,false,false,false,false,false,,false,false,false,false,,CHIMIB,50192100,false,false
262,Boneless,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,true,productos/61a39d63-a26e-42e2-8cc5-d92590094797.webp,Boneless,50192100,true,false
270,Camarón,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/395cb6eb-2da9-4370-9bef-603bc252a5e3.webp,Camarón,50192100,true,false
282,Pastor,1,56,true,17,true,false,false,false,false,false,,false,true,false,false,false,,false,false,false,false,productos/b8355177-2402-485a-b0d2-56b2f07850a5.webp,Pastor,50192100,true,false
298,Alitas,1,42,true,17,false,false,false,false,false,true,orden,false,true,false,true,false,17,false,false,false,false,productos/4354f4ca-2ddf-4206-a69e-7db86ea5bad2.webp,ALITAS,50192100,false,false
318,Boneless,1,42,true,17,false,false,false,false,false,true,ORDEN,false,true,false,true,false,17,false,false,false,false,productos/5421f250-5f62-4b6d-be58-68f65020c23a.webp,BONLSS,50192100,false,false
293,Nuggets,1,42,true,17,false,false,false,false,false,false,orden,false,true,false,true,false,17,false,false,false,false,productos/e092daff-2a89-4742-a1de-5a34cabbf9d3.webp,NGGS,50192100,false,false




-- precios de los productos y tamaños 
-- auto-generated definition
create table eccs_producto_servicio_precios
(
    id                            bigserial
        primary key,
    id_eccs_producto_servicio     integer
        constraint id_eccs_producto_servicio_fkey
            references eccs_producto_servicio,
    fecha_registro                timestamp      default now(),
    precio                        numeric        default 0.00,
    is_disponible_plataforma      boolean        default false,
    precio_plataforma             numeric        default 0.00,
    id_eccs_sucursal              integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    activo                        boolean        default true,
    descripcion                   varchar,
    piezas                        smallint,
    icono                         text,
    id_eccs_caja_pizza_uso        integer
        constraint fk_producto_precio_caja_pizza
            references eccs_caja_pizza,
    precio_ingrediente_extra      numeric(12, 4) default 0.0000,
    is_permite_combinada          boolean        default false,
    is_aplica_precio_una_sola     boolean        default false,
    is_aplica_precio_aplica_2_x_1 boolean        default false,
    is_aplica_plataforma          boolean        default false,
    is_aplica_refresco_gratis     boolean        default false,
    orden_arma_tu_pizza           varchar,
    id_eccs_tamano_pizza          integer
        constraint fk_eccs_producto_servicio_precios
            references eccs_producto_servicio_precios,
    codigo                        varchar,
    is_pizza_selector_preventa    boolean        default false,
    imagen_url                    varchar,
    icon                          varchar,
    precio_1_sola_selector        numeric        default 0.00
);

2,254,2026-10-07 19:38:51.474436,9.99,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
93,264,2026-11-10 12:39:44.408831,425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
126,273,2026-11-10 12:52:15.831400,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
131,275,2026-11-10 12:53:18.155237,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
136,276,2026-11-10 12:54:54.694558,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
141,277,2026-11-10 13:04:53.434314,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
174,283,2026-11-10 13:38:52.931467,305,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
101,262,2026-11-10 12:44:43.173901,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
116,271,2026-11-10 12:49:05.427095,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
113,270,2026-11-10 12:48:24.923291,425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
103,262,2026-11-10 12:45:12.604872,425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
108,269,2026-11-10 12:47:15.218273,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
118,271,2026-11-10 12:49:45.940514,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
123,272,2026-11-10 12:51:29.656493,425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
128,273,2026-11-10 12:52:40.238045,425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
133,275,2026-11-10 12:54:19.695578,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
138,276,2026-11-10 12:55:15.874741,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
159,280,2026-11-10 13:29:57.122107,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
96,265,2026-11-10 12:42:42.852962,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
102,262,2026-11-10 12:44:55.838467,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
134,275,2026-11-10 12:54:28.282944,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
95,265,2026-11-10 12:42:24.680540,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
100,262,2026-11-10 12:44:30.581773,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
114,270,2026-11-10 12:48:35.518370,485,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
109,269,2026-11-10 12:47:25.439100,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
119,271,2026-11-10 12:49:55.146999,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
124,272,2026-11-10 12:51:42.270968,485,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
107,269,2026-11-10 12:47:04.750373,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
129,273,2026-11-10 12:52:54.368597,485,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
105,269,2026-11-10 12:46:32.880504,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
91,264,2026-11-10 12:39:05.340470,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,productos_tamanos/bc606501-c5c7-439b-9b80-53924b99a0ba.webp,,245
110,270,2026-11-10 12:47:39.179893,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
115,271,2026-11-10 12:48:50.907320,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
120,272,2026-11-10 12:50:03.811817,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
125,273,2026-11-10 12:52:04.176752,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
130,275,2026-11-10 12:53:04.550029,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
135,276,2026-11-10 12:54:39.257943,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
140,277,2026-11-10 13:04:43.094635,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
47,,2026-11-04 10:45:19.017164,255,false,285,17,true,ExtraGrande,0,,15,16.0000,true,true,true,true,false,4,,,true,,size-extragrande.png,0
44,274,2026-11-04 10:39:54.698907,55,false,119,17,true,,0,,17,8.0000,false,false,false,false,false,1,,,false,,,0
49,,2026-11-04 10:46:46.170469,149,false,149,17,true,Corazón,0,,15,16.0000,true,false,false,false,false,6,,,false,,size-corazon.png,0
111,270,2026-11-10 12:48:02.280535,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,productos_tamanos/60cb8480-a3b4-4825-974b-fb277f4ad492.webp,,225
112,270,2026-11-10 12:48:14.348119,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
97,265,2026-11-10 12:43:00.157126,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
98,265,2026-11-10 12:43:13.507522,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
117,271,2026-11-10 12:49:18.524981,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
122,272,2026-11-10 12:50:38.148361,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
127,273,2026-11-10 12:52:25.933992,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
132,275,2026-11-10 12:53:31.531300,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
137,276,2026-11-10 12:55:05.601598,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
121,272,2026-11-10 12:50:25.180595,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
92,264,2026-11-10 12:39:15.808234,485,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
152,279,2026-11-10 13:08:38.186144,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
146,278,2026-11-10 13:06:09.232505,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
151,279,2026-11-10 13:08:15.381208,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
156,280,2026-11-10 13:29:16.936936,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
161,281,2026-11-10 13:35:46.438646,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
166,282,2026-11-10 13:36:41.190037,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
157,280,2026-11-10 13:29:31.974985,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
172,283,2026-11-10 13:38:30.701819,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
173,283,2026-11-10 13:38:41.652186,55,false,0,17,true,,,,,0.0000,false,false,false,false,false,,50,,false,,,0
178,284,2026-11-10 13:40:03.966517,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
182,285,2026-11-10 13:54:58.659429,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
187,286,2026-11-10 14:02:47.092683,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
193,287,2026-11-10 14:06:44.321575,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
144,277,2026-11-10 13:05:22.793870,485,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
197,288,2026-11-10 14:08:45.280059,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
203,289,2026-11-10 14:10:12.222911,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,,,0
215,298,2026-11-10 19:51:17.031931,169,true,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
207,292,2026-11-10 14:37:26.134879,109,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
162,281,2026-11-10 13:35:56.006572,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
209,293,2026-11-10 15:08:46.630925,69,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
223,318,2026-12-05 13:10:57.858685,189,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
210,294,2026-11-10 15:53:17.669049,69,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
167,282,2026-11-10 13:37:32.014901,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
179,284,2026-11-10 13:53:54.709893,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
183,285,2026-11-10 13:55:09.341390,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
188,286,2026-11-10 14:03:09.755624,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
220,297,2026-12-02 13:11:20.627133,120,true,150,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
192,287,2026-11-10 14:06:29.805222,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
45,,2026-11-04 10:44:10.167192,225,false,245,17,true,Mediana,0,,14,12.0000,true,true,true,true,false,2,,,true,,size-mediana.png,0
222,319,2026-12-05 13:07:35.871068,69,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
224,320,2026-12-05 13:11:32.350554,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
225,321,2026-12-05 13:12:55.993396,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
226,324,2026-12-05 16:55:33.436068,69,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
227,359,2026-12-08 22:48:31.495871,19,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
228,361,2026-12-09 17:42:21.860725,23,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
229,362,2026-12-09 17:43:31.358458,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
230,360,2026-12-09 17:55:40.066989,45,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
231,363,2026-12-09 17:55:56.657078,45,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
232,364,2026-12-09 17:56:18.969668,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
233,366,2026-12-09 17:57:25.969290,45,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
234,365,2026-12-09 17:57:45.774709,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
219,295,2026-12-02 13:10:23.284201,15,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
198,288,2026-11-10 14:09:00.905220,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
202,289,2026-11-10 14:09:55.239080,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
149,278,2026-11-10 13:06:51.833749,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
154,279,2026-11-10 13:09:03.040154,375,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
164,281,2026-11-10 13:36:14.230826,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
170,282,2026-11-10 13:38:06.615049,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
200,288,2026-11-10 14:09:20.293060,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
150,278,2026-11-10 13:08:03.582614,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
176,283,2026-11-10 13:39:25.414822,369,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
185,285,2026-11-10 13:55:58.248005,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
190,286,2026-11-10 14:03:35.201606,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
195,287,2026-11-10 14:07:17.977262,415,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
155,279,2026-11-10 13:09:23.315385,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
160,280,2026-11-10 13:30:06.866467,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
165,281,2026-11-10 13:36:25.594579,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
171,282,2026-11-10 13:38:16.532157,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
177,283,2026-11-10 13:39:48.740361,435,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
181,284,2026-11-10 13:54:44.330354,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
191,286,2026-11-10 14:04:54.539157,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
196,287,2026-11-10 14:08:02.513345,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
201,288,2026-11-10 14:09:29.588742,475,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
206,289,2026-11-10 14:10:43.893767,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
148,278,2026-11-10 13:06:39.456199,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
153,279,2026-11-10 13:08:53.041365,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
158,280,2026-11-10 13:29:44.773276,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
168,282,2026-11-10 13:37:42.254823,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
175,283,2026-11-10 13:39:03.356524,339,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
180,284,2026-11-10 13:54:16.837080,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
184,285,2026-11-10 13:55:40.340654,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
189,286,2026-11-10 14:03:20.747603,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
194,287,2026-11-10 14:06:59.427057,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
199,288,2026-11-10 14:09:10.503141,375,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
147,278,2026-11-10 13:06:27.099173,319,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,,,225
143,277,2026-11-10 13:05:13.102876,4425,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
235,365,2026-12-09 17:58:01.514359,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
236,296,2026-12-09 17:58:44.437991,30,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
266,367,2026-12-18 14:47:30.066740,29,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
267,368,2026-12-18 14:48:10.213283,45,false,0,17,true,,,,,0.0000,false,false,false,false,false,,,,false,,,0
94,264,2026-11-10 12:41:03.536030,179,false,0,17,true,,,,,0.0000,false,false,false,false,false,,49,,false,productos_tamanos/2f1c44f7-f27c-4b58-a742-2bfbcb67f92c.webp,,0
237,,2026-12-17 13:10:21.427069,55,false,119,17,true,Personal,0,,17,8.0000,false,false,false,true,true,1,,Person,true,,size-personal.png,0
48,,2026-11-04 10:45:53.420430,295,false,309,17,true,Familiar,0,,16,20.0000,true,true,true,true,false,5,,,true,,size-familiar.png,0
50,,2026-11-04 10:47:38.170053,59,false,0,17,true,Mini,0,,17,5.0000,false,true,false,false,false,"",,"",false,,size-mini.png,0
46,,2026-11-04 10:44:40.134744,245,false,265,17,true,Grande,0,,13,14.0000,true,true,true,true,false,3,,,true,,size-grande.png,0
239,265,2026-12-17 13:38:19.500014,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,BEEFP,false,,,0
240,262,2026-12-17 13:38:29.762375,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
241,269,2026-12-17 13:38:37.919862,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
242,270,2026-12-17 13:38:45.953444,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
243,271,2026-12-17 13:45:10.788574,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
245,273,2026-12-17 13:45:36.931834,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
246,274,2026-12-17 13:46:08.432974,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
244,272,2026-12-17 13:45:26.444650,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
247,275,2026-12-17 13:46:38.113881,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
248,276,2026-12-17 13:46:47.205131,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
250,277,2026-12-17 13:49:37.638692,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
251,278,2026-12-17 13:49:46.827036,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
252,279,2026-12-17 13:49:55.756141,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
253,280,2026-12-17 13:50:08.259246,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
254,281,2026-12-17 13:50:17.869831,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
255,282,2026-12-17 13:50:26.366127,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
256,283,2026-12-17 13:50:32.786478,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
257,284,2026-12-17 13:50:41.807123,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
258,285,2026-12-17 13:51:14.331642,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
259,286,2026-12-17 13:51:24.055572,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
260,287,2026-12-17 13:51:34.625112,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
261,288,2026-12-17 13:51:42.112758,99,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
262,289,2026-12-17 13:51:48.703487,89,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,"",false,,,0
238,264,2026-12-17 13:37:56.091415,109,false,119,17,true,,,,,0.0000,false,false,false,false,false,,237,BBQCHICKENP,false,,,0
205,289,2026-11-10 14:10:33.532345,395,false,285,17,true,,,,,0.0000,false,false,false,false,false,,47,"",false,,,255
104,262,2026-11-10 12:45:28.472487,485,false,285,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
139,276,2026-11-10 12:55:31.577492,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
186,285,2026-11-10 13:56:08.179435,455,false,309,17,true,,,,,0.0000,false,false,false,false,false,,48,"",false,,,295
142,277,2026-11-10 13:05:03.631074,385,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
163,281,2026-11-10 13:36:04.615812,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
204,289,2026-11-10 14:10:24.081253,359,false,265,17,true,,,,,0.0000,false,false,false,false,false,,46,"",false,,,245
90,264,2026-11-10 12:38:51.824064,355,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,productos_tamanos/f3e329d0-598d-4655-ad26-41b4f32b7b06.webp,,225
99,265,2026-11-10 12:44:21.226739,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,productos_tamanos/a477dd88-deba-4356-bba4-164993a0ab3d.webp,,225
106,269,2026-11-10 12:46:52.258693,345,false,245,17,true,,,,,0.0000,false,false,false,false,false,,45,"",false,productos_tamanos/a58ce98b-b5e4-4236-b9a1-2a9373311844.webp,,225



create table eccs_caja_pizza_uso
(
    id          serial
        primary key,
    descripcion varchar,
    activa      boolean default true
);

3,AMBOS,true
2,PRODUCTO,true
1,PIZZA,true


-- auto-generated definition
create table eccs_caja_pizza
(
    id                     serial
        primary key,
    descripcion            varchar,
    id_eccs_caja_pizza_uso integer
        constraint id_eccs_caja_pizza_uso_fkey
            references eccs_caja_pizza_uso,
    activa                 boolean default true,
    id_eccs_sucursal       integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    codigo                 varchar
);


13,CAJA 14,1,true,17,
14,CAJA 13,3,true,17,
15,CAJA 15,1,true,17,
16,CAJA 16,1,true,17,
17,CAJA CHICA,3,true,17,
18,CAJA MINI,2,true,17,


-- aqui tenemos promociones 
create table eccs_promociones
(
    id               bigserial
        primary key,
    descripcion      varchar,
    id_tipo_precio   integer
        constraint id_eccs_promociones_tipo_precio_fkey
            references eccs_promociones_tipo_precio,
    rango_fecha      boolean default false,
    fecha_inicio     timestamp,
    fecha_final      timestamp,
    activa           boolean default true,
    id_eccs_sucursal integer
        constraint id_eccs_sucursal_fkey
            references eccs_sucursal,
    precio           numeric default 0.00,
    precio_adicional numeric default 0.00,
    codigo           varchar,
    constraint chk_promociones_fechas
        check ((rango_fecha = false) OR
               ((fecha_inicio IS NOT NULL) AND (fecha_final IS NOT NULL) AND (fecha_final >= fecha_inicio)))
);

8,TEST,2,false,,,true,1,100,0,""
1,ORILLA DE QUESO CON REFRESCO,1,true,2026-10-16 00:00:00.000000,2026-10-30 00:00:00.000000,true,1,1200,0,promocion1
9,PIZZA GRANDE 129,1,false,,,true,17,129,0,PROMO129
11,PIZZA GRANDE 139,1,false,,,true,17,139,0,PROMO1339



-- auto-generated definition
create table eccs_promociones_dias
(
    id           bigserial
        primary key,
    id_promocion bigint   not null
        references eccs_promociones
            on delete cascade,
    dia_semana   smallint not null
        constraint chk_promociones_dias_semana
            check ((dia_semana >= 0) AND (dia_semana <= 7)),
    constraint uq_promocion_dia
        unique (id_promocion, dia_semana)
);

3,1,0
7,9,0
9,11,0



create table eccs_promociones_meses
(
    id           bigserial
        primary key,
    id_promocion bigint   not null
        references eccs_promociones
            on delete cascade,
    mes          smallint not null
        constraint chk_promociones_meses_mes
            check ((mes >= 0) AND (mes <= 12)),
    constraint uq_promocion_mes
        unique (id_promocion, mes)
);

3,1,0
7,9,0
9,11,0



-- auto-generated definition
create table eccs_venta_produccion
(
    id                             bigint generated always as identity
        primary key,
    fecha_creacion                 timestamp     default now(),
    id_eccs_comprobante_venta      integer                    not null
        references eccs_comprobante_venta,
    id_eccs_producto               integer
        references eccs_producto_servicio,
    id_eccs_sucursal               integer
        references eccs_sucursal,
    id_pc                          integer,
    cantidad                       numeric(8, 2) default 1    not null,
    activo                         boolean       default true not null,
    id_eccs_comprobante_venta_info integer
        references eccs_comprobante_venta_info,
    id_producto_precio_tamano      integer
        references eccs_producto_servicio_precios
);

-- auto-generated definition
create table eccs_venta_produccion_detalle
(
    id                            bigserial
        primary key,
    id_eccs_venta_produccion      bigint                    not null
        references eccs_venta_produccion,
    id_eccs_producto              integer
        constraint eccs_producto_servicio_fkey
            references eccs_producto_servicio,
    id_eccs_producto_especialidad integer
        constraint eccs_producto_especialidad_fkey
            references eccs_producto_servicio,
    id_eccs_producto_produccion   integer
        constraint eccs_producto_produccion_fkey
            references eccs_producto_servicio,
    id_eccs_comprobante_venta     integer                   not null
        constraint eccs_comprobante_venta_fkey
            references eccs_comprobante_venta,
    cantidad                      numeric(8, 2) default 0.0 not null,
    precio                        numeric(8, 2) default 0.0 not null,
    costo                         numeric(8, 2) default 0.0 not null,
    id_eccs_sucursal              integer
        constraint eccs_sucursal_fkey
            references eccs_sucursal,
    activo                        boolean       default true,
    is_salsa                      boolean       default false,
    is_orilla                     boolean       default false,
    id_eccs_lado_pizza            integer
        constraint eccs_lado_pizza_fkey
            references eccs_lado_pizza,
    is_ingrediente                boolean       default false,
    id_pc                         integer,
    id_producto_precio_tamano     integer
        constraint eccs_producto_servicio_precios_fkey
            references eccs_producto_servicio_precios,
    is_fue_agregado               boolean       default false
);


-- auto-generated definition
create table eccs_pizza_especialidades
(
    id                            bigserial
        primary key,
    id_eccs_producto              integer
        constraint eccs_producto_servicio_fkey
            references eccs_producto_servicio,
    id_eccs_producto_especialidad integer
        constraint eccs_producto_especialidad_fkey
            references eccs_producto_servicio,
    cantidad_producto             numeric(12, 4) default 1.0 not null,
    precio_producto               numeric(12, 2) default 0.0 not null,
    costo_producto                numeric(12, 2) default 0.0 not null,
    id_eccs_sucursal              integer
        constraint eccs_sucursal_fkey
            references eccs_sucursal,
    activa                        boolean        default true,
    constraint uq_pizza_especialidad_ingrediente_sucursal
        unique (id_eccs_producto_especialidad, id_eccs_producto, id_eccs_sucursal),
    constraint campos_unicos_eccs_pizza_especialidades
        unique (id_eccs_producto_especialidad, id_eccs_producto)
);