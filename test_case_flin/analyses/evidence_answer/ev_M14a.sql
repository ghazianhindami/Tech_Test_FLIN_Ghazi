SELECT
    scope AS country,
    COUNT(CASE WHEN dpd = 0 THEN loan_id END) AS current_loans
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND active = 1
GROUP BY scope
ORDER BY country
