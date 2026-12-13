WITH origen AS (
    SELECT COUNT(*) AS total
    FROM {{ ref('stg_github_releases') }}
),

destino AS (
    SELECT
        COUNT(*) AS total,
        COUNT(DISTINCT release_id) AS ids_unicos,
        COALESCE(SUM(release_count), 0) AS publicaciones
    FROM {{ ref('fact_releases') }}
)

SELECT
    o.total AS total_origen,
    d.total AS total_destino,
    d.ids_unicos,
    d.publicaciones
FROM origen AS o
CROSS JOIN destino AS d
WHERE o.total <> d.total
   OR d.total <> d.ids_unicos
   OR d.total <> d.publicaciones
