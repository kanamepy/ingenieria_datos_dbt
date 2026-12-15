WITH facturacion AS (
    SELECT
        factura_id,
        SUM(importe_neto) AS importe_neto,
        SUM(importe_iva) AS importe_iva,
        SUM(importe_total) AS total_facturado
    FROM {{ ref('fact_ventas') }}
    GROUP BY factura_id
),
pagos AS (
    SELECT
        factura_id,
        SUM(importe_cobrado) AS total_cobrado,
        MAX(fecha_cobro) AS ultimo_cobro
    FROM {{ ref('stg_cobranzas') }}
    GROUP BY factura_id
),
saldos AS (
    SELECT
        f.factura_id,
        c.cliente_id,
        c.nombre_cliente,
        c.ciudad,
        c.segmento,
        f.fecha_factura,
        f.fecha_vencimiento,
        f.moneda,
        v.importe_neto,
        v.importe_iva,
        v.total_facturado,
        COALESCE(p.total_cobrado, 0) AS total_cobrado,
        v.total_facturado -
            COALESCE(p.total_cobrado, 0) AS saldo_pendiente,
        p.ultimo_cobro
    FROM {{ ref('stg_facturas') }} f
    JOIN {{ ref('dim_cliente') }} c
        ON f.cliente_id = c.cliente_id
    JOIN facturacion v
        ON f.factura_id = v.factura_id
    LEFT JOIN pagos p
        ON f.factura_id = p.factura_id
)
SELECT *,
    CASE
        WHEN saldo_pendiente < 0 THEN 'Sobrepago'
        WHEN saldo_pendiente = 0 THEN 'Cobrado'
        WHEN total_cobrado > 0 THEN 'Parcial'
        ELSE 'Pendiente'
    END AS estado_cobranza,
    CASE
        WHEN saldo_pendiente > 0
        THEN GREATEST(
            date_diff('day', fecha_vencimiento, CURRENT_DATE),
            0
        )
        ELSE 0
    END AS dias_mora
FROM saldos
