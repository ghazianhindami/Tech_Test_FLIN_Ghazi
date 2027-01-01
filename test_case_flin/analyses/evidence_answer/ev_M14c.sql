SELECT
    scope AS country,
    COUNT(CASE WHEN dpd BETWEEN 30 AND 59 THEN loan_id END) AS dpd_30_59
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND active = 1
GROUP BY scope
ORDER BY country
