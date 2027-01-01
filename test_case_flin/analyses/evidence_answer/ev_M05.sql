SELECT
    country,
    COUNT(DISTINCT customer_id) AS unique_individuals
FROM {{ ref('int_crm_leads_distinct_people') }}
GROUP BY country
ORDER BY country
