SELECT
    COUNT(*) AS unique_tradelines
FROM {{ ref('int_bureau_tradelines') }}
WHERE overlap_flag = 0
