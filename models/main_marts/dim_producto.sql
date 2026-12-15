SELECT
    producto_id,
    nombre_producto,
    categoria,
    precio_unitario
FROM {{ ref('stg_productos') }}
