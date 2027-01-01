SELECT
    scope AS country,
    COUNT(*) AS total_mature_loans
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND mature = 1
GROUP BY scope
ORDER BY country
