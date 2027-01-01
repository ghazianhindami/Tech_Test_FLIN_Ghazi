SELECT
    scope AS country,
    COUNT(*) AS total_leads_october
FROM {{ ref('int_crm_leads_flagged') }}
WHERE is_qa = 0
    AND local_day >= '2026-10-01'
    AND local_day < '2026-11-01'
GROUP BY scope
ORDER BY country
