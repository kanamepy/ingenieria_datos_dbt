SELECT
    cliente_id,
    nombre_cliente,
    ciudad,
    segmento
FROM {{ ref('stg_clientes') }}
