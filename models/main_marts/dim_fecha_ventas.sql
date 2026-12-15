WITH fechas AS (
    SELECT CAST(fecha AS DATE) AS fecha
    FROM generate_series(
        DATE '2026-01-01',
        DATE '2027-01-31',
        INTERVAL '1 day'
    ) AS calendario(fecha)
)
SELECT
    CAST(strftime(fecha, '%Y%m%d') AS INTEGER) AS fecha_id,
    fecha,
    YEAR(fecha) AS anio,
    MONTH(fecha) AS mes,
    DAY(fecha) AS dia,
    QUARTER(fecha) AS trimestre
FROM fechas
