SELECT
    CAST(id AS BIGINT) AS pokemon_id,
    name AS pokemon_name,
    base_experience,
    height AS height_dm,
    weight AS weight_hg,
    is_default

FROM {{ source('pokeapi', 'pokemon') }}
