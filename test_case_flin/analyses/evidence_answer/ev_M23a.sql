SELECT
    COUNT(*) AS total_clik_facilities
FROM {{ ref('int_bureau_tradelines') }}
WHERE bureau = 'CLIK'
