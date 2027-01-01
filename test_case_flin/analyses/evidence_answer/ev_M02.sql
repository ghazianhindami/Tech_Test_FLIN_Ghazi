SELECT
    scope AS country,
    SUM(is_qa) AS total_test_records
FROM {{ ref('int_crm_leads_flagged') }}
GROUP BY scope
ORDER BY country
