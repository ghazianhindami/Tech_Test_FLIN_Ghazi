SELECT
    country,
    COUNT(*) AS total_valid_leads
FROM {{ ref('int_crm_leads_exc_test') }}
GROUP BY country
ORDER BY country
