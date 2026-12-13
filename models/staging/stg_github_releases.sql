SELECT
    CAST(id AS BIGINT) AS release_id,
    repository AS repository_full_name,
    tag_name,
    name AS release_name,
    CAST(created_at AS TIMESTAMP) AS created_at,
    CAST(published_at AS TIMESTAMP) AS published_at,
    prerelease,
    draft

FROM {{ source('github', 'releases') }}
