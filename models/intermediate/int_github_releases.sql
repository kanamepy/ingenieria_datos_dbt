SELECT
    l.release_id,
    r.repository_id,
    l.repository_full_name,
    l.tag_name,
    l.release_name,
    l.created_at,
    l.published_at,
    CAST(l.published_at AS DATE) AS publication_date,
    CAST(
        strftime(l.published_at, '%Y%m%d')
        AS INTEGER
    ) AS date_id,
    l.prerelease,
    l.draft,
    1 AS release_count

FROM {{ ref('stg_github_releases') }} AS l

LEFT JOIN {{ ref('stg_github_repositories') }} AS r
    ON l.repository_full_name = r.full_name
