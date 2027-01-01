SELECT
    scope AS country,
    COUNT(CASE WHEN dpd >= 90 THEN loan_id END) AS dpd_90_plus
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND active = 1
GROUP BY scope
ORDER BY country
