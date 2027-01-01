SELECT
    scope AS country,
    SUM(bad6) AS total_bad_loans
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND mature = 1
GROUP BY scope
ORDER BY country
