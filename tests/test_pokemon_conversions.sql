SELECT
    pokemon_id,
    pokemon_name,
    height_dm,
    height_m,
    weight_hg,
    weight_kg
FROM {{ ref('mart_pokemon') }}
WHERE height_dm IS NULL
   OR height_m IS NULL
   OR weight_hg IS NULL
   OR weight_kg IS NULL
   OR ABS(height_m - height_dm / 10.0) > 0.000001
   OR ABS(weight_kg - weight_hg / 10.0) > 0.000001
