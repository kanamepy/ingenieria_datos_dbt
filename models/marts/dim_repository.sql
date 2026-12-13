SELECT
    repository_id,
    repository_name,
    full_name,
    language,
    size,
    is_fork

FROM {{ ref('stg_github_repositories') }}
