SELECT
    CAST(producto_id AS INTEGER) AS producto_id,
    TRIM(nombre) AS nombre_producto,
    TRIM(categoria) AS categoria,
    CAST(precio_unitario AS DECIMAL(15,2)) AS precio_unitario
FROM {{ source('mysql_ventas', 'productos') }}
