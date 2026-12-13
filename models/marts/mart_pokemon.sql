SELECT
    pokemon_id,
    pokemon_name,
    base_experience,
    height_dm,
    weight_hg,
    height_dm / 10.0 AS height_m,
    weight_hg / 10.0 AS weight_kg,
    is_default

FROM {{ ref('stg_pokemon') }}
