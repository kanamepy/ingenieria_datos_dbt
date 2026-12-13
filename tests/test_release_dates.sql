-- GitHub created_at corresponde a la fecha del commit.
-- No representa necesariamente la creacion del release.
-- Referencia:
-- https://docs.github.com/en/rest/releases/releases

SELECT
    release_id,
    tag_name,
    created_at,
    published_at,
    draft
FROM {{ ref('int_github_releases') }}
WHERE
    (draft = false AND published_at IS NULL)
    OR published_at > CURRENT_TIMESTAMP
