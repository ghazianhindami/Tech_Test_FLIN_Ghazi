SELECT
    COUNT(*) AS total_overlap
FROM {{ ref('int_bureau_tradelines') }}
WHERE overlap_flag = 1
