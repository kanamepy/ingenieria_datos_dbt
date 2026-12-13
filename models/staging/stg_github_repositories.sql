SELECT
    CAST(id AS BIGINT) AS repository_id,
    name AS repository_name,
    full_name,
    COALESCE(language, 'Sin especificar') AS language,
    size,
    fork AS is_fork

FROM {{ source('github', 'repositories') }}
