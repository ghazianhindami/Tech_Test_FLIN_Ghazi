SELECT
    scope AS country,
    AVG(bad6) AS bad_rate
FROM {{ ref('fct_loan_snapshot') }}
WHERE scenario = 'clean'
    AND mature = 1
GROUP BY scope
ORDER BY country
