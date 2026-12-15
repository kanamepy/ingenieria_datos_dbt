SELECT
    CAST(factura_id AS INTEGER) AS factura_id,
    CAST(cliente_id AS INTEGER) AS cliente_id,
    CAST(fecha_factura AS DATE) AS fecha_factura,
    CAST(fecha_vencimiento AS DATE) AS fecha_vencimiento,
    UPPER(TRIM(moneda)) AS moneda
FROM {{ source('mysql_ventas', 'facturas') }}
