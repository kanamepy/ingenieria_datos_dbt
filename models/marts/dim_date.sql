WITH limites AS (

    SELECT
        MIN(publication_date) AS fecha_inicio,
        MAX(publication_date) AS fecha_fin
    FROM {{ ref('int_github_releases') }}

),

calendario AS (

    SELECT fecha
    FROM limites,
    LATERAL generate_series(
        fecha_inicio,
        fecha_fin,
        INTERVAL '1 day'
    ) AS serie(fecha)

)

SELECT
    CAST(strftime(fecha, '%Y%m%d') AS INTEGER) AS date_id,
    CAST(fecha AS DATE) AS full_date,
    YEAR(fecha) AS year,
    MONTH(fecha) AS month,
    DAY(fecha) AS day,
    QUARTER(fecha) AS quarter

FROM calendario
