SELECT
    CAST(cliente_id AS INTEGER) AS cliente_id,
    TRIM(nombre) AS nombre_cliente,
    TRIM(ciudad) AS ciudad,
    TRIM(segmento) AS segmento
FROM {{ source('mysql_ventas', 'clientes') }}
