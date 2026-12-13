SELECT
    f.release_id,
    r.repository_id,
    d.date_id,
    f.tag_name,
    f.published_at,
    f.prerelease,
    f.release_count

FROM {{ ref('int_github_releases') }} AS f

LEFT JOIN {{ ref('dim_repository') }} AS r
    ON f.repository_id = r.repository_id

LEFT JOIN {{ ref('dim_date') }} AS d
    ON f.date_id = d.date_id
