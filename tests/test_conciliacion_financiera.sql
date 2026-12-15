WITH origen AS (
    SELECT
        SUM(cantidad * precio_unitario) AS neto,
        SUM(ROUND(cantidad * precio_unitario *
            tasa_iva / 100, 2)) AS iva
    FROM {{ source('mysql_ventas', 'detalle_facturas') }}
),
cobranzas AS (
    SELECT SUM(importe) AS cobrado
    FROM {{ source('mysql_ventas', 'cobranzas') }}
),
destino AS (
    SELECT
        SUM(importe_neto) AS neto,
        SUM(importe_iva) AS iva,
        SUM(total_facturado) AS facturado,
        SUM(total_cobrado) AS cobrado,
        SUM(saldo_pendiente) AS saldo
    FROM {{ ref('fact_cuentas_por_cobrar') }}
),
conciliacion AS (
    SELECT
        ROUND(o.neto - d.neto, 2) AS diferencia_neto,
        ROUND(o.iva - d.iva, 2) AS diferencia_iva,
        ROUND(o.neto + o.iva - d.facturado, 2) AS diferencia_facturado,
        ROUND(c.cobrado - d.cobrado, 2) AS diferencia_cobrado,
        ROUND(o.neto + o.iva - c.cobrado - d.saldo, 2) AS diferencia_saldo
    FROM origen o
    CROSS JOIN cobranzas c
    CROSS JOIN destino d
)
SELECT *
FROM conciliacion
WHERE diferencia_neto IS DISTINCT FROM 0
   OR diferencia_iva IS DISTINCT FROM 0
   OR diferencia_facturado IS DISTINCT FROM 0
   OR diferencia_cobrado IS DISTINCT FROM 0
   OR diferencia_saldo IS DISTINCT FROM 0
