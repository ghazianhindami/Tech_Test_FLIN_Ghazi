SELECT
    COUNT(*) AS total_afpi
FROM {{ ref('int_bureau_tradelines') }}
WHERE bureau = 'AFPI'
