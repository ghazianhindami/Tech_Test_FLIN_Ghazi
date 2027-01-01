SELECT
    country,
    COUNT(DISTINCT NULLIF(national_id_hash, '')) AS unique_applicants
FROM {{ ref('stg_application') }}
GROUP BY country
ORDER BY country
