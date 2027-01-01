SELECT
    country,
    COUNT(DISTINCT app_id) AS total_applications
FROM {{ ref('stg_application') }}
GROUP BY country
ORDER BY country
