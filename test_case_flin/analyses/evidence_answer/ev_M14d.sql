SELECT
    scope AS country,
    COUNT(CASE WHEN dpd BETWEEN 60 AND 89 THEN loan_id END) AS dpd_60_89
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND active = 1
GROUP BY scope
ORDER BY country
