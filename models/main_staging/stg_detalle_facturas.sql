WITH base AS (
    SELECT
        CAST(detalle_id AS INTEGER) AS detalle_id,
        CAST(factura_id AS INTEGER) AS factura_id,
        CAST(producto_id AS INTEGER) AS producto_id,
        CAST(cantidad AS INTEGER) AS cantidad,
        CAST(precio_unitario AS DECIMAL(15,2)) AS precio_unitario,
        CAST(tasa_iva AS DECIMAL(5,2)) AS tasa_iva
    FROM {{ source('mysql_ventas', 'detalle_facturas') }}
),
calculos AS (
    SELECT *,
        CAST(cantidad * precio_unitario AS DECIMAL(18,2)) AS importe_neto
    FROM base
),
impuestos AS (
    SELECT *,
        CAST(ROUND(importe_neto * tasa_iva / 100, 2) AS DECIMAL(18,2)) AS importe_iva
    FROM calculos
)
SELECT *,
    CAST(importe_neto + importe_iva AS DECIMAL(18,2)) AS importe_total
FROM impuestos
