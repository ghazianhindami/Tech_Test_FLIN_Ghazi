SELECT
    COUNT(*) AS total_flagged_overrides
FROM {{ ref('stg_application') }}
WHERE override_flag = 'Y'
