SELECT
    country,
    COUNT(DISTINCT phone) AS total_unique_phone_numbers
FROM {{ ref('int_crm_leads_exc_test') }}
GROUP BY country
ORDER BY country
