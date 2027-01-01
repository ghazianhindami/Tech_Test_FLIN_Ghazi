SELECT
    scope AS country,
    COUNT(CASE WHEN dpd BETWEEN 1 AND 29 THEN loan_id END) AS dpd_1_29
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND active = 1
GROUP BY scope
ORDER BY country
