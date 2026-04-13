-- caso 1
-- generar un listado para identificar a los clientes de la compania que son trabajadores dependientes con profesion u oficio de contador o vendedor
-- solo clientes inscritos cuyo anno de inscriopcion es mayor al promedio redondeado de todos los anos de inscripcion de los clientes
-- el promedio redondeado de anos debe ser obtenido en subcons

-- rut cliente
-- nombre cliente
-- profesion cliente
-- fecha de inscripcion
-- direccion cliente

-- considerar alias
-- respetar formatos
-- ordernar por rut de cliente asc
SELECT
    to_char(c.numrun, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.''')
    || '-'
    || c.dvrun                 AS "RUT CLIENTE",
    initcap(c.pnombre)
    || ' '
    || initcap(c.appaterno)    AS "NOMBRE CLIENTE",
    upper(po.nombre_prof_ofic) AS "PROFESION CLIENTE",
    c.fecha_inscripcion        AS "FECHA INSCRIPCION",
    c.direccion                AS "DIRECCION CLIENTE"
FROM
    cliente          c
    LEFT JOIN profesion_oficio po ON c.cod_prof_ofic = po.cod_prof_ofic
WHERE
    po.cod_prof_ofic IN ( 5, 18 )
    AND ( EXTRACT(YEAR FROM c.fecha_inscripcion) > (
        SELECT
            round(
                avg(extract(YEAR FROM c.fecha_inscripcion)),
                0
            )
        FROM
            cliente c
    ) )
ORDER BY
    c.numrun ASC;


-- caso 2
-- identificar clientes especificos para ofrecer aumentos
-- basadao en grupo etario
-- comparacion con comportamiento historico

-- desplegar rut y edades
-- mostrar cupo disponible para compras pero cuyo monto es superior o igual al maxio cupo disponible del anno anterior actual
-- almacenar la informacion resultante en la tabla CLIENTE_CUPOS_COMPRA que se crea en base a esta consulta
-- usar sc para el maximo cupo disponible del anno pasado

-- rut_cliente
-- edad
-- cupo_disponible_compra
-- tipo_cliente

-- considerar alias
-- repetar formatos
-- ordenar por edad asc

DROP TABLE cliente_cupos_compra;

CREATE TABLE cliente_cupos_compra
    AS
        SELECT
            to_char(c.numrun, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.''')
            || '-'
            || c.dvrun                                                                       AS "RUT CLIENTE",
            round(months_between(sysdate, c.fecha_nacimiento) / 12,
                  0)                                                                         AS "EDAD",
            to_char(tjc.cupo_disp_compra, 'l999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.''') AS "CUPO_DISPONIBLE_COMPRA",
            upper(tpc.nombre_tipo_cliente)                                                   AS "TIPO_CLIENTE"
        FROM
                 cliente c
            INNER JOIN tipo_cliente    tpc ON c.cod_tipo_cliente = tpc.cod_tipo_cliente
            INNER JOIN tarjeta_cliente tjc ON tjc.numrun = c.numrun
        WHERE
            ( tjc.cupo_disp_compra >= (
                SELECT
                    MAX(tjc.cupo_disp_compra)
                FROM
                    tarjeta_cliente tjc
                WHERE
                    EXTRACT(YEAR FROM tjc.fecha_solic_tarjeta) = ( EXTRACT(YEAR FROM sysdate) - 1 )
            ) )
        ORDER BY
            round(months_between(sysdate, c.fecha_nacimiento) / 12,
                  0) ASC;

SELECT
    *
FROM
    cliente_cupos_compra;