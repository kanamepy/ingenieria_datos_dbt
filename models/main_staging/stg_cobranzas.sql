SELECT
    CAST(cobranza_id AS INTEGER) AS cobranza_id,
    CAST(factura_id AS INTEGER) AS factura_id,
    CAST(fecha_cobro AS DATE) AS fecha_cobro,
    CAST(importe AS DECIMAL(18,2)) AS importe_cobrado,
    TRIM(medio_pago) AS medio_pago
FROM {{ source('mysql_ventas', 'cobranzas') }}
