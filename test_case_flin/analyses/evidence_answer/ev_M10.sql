SELECT
    scope AS country,
    COUNT(CASE WHEN divisor = 100 THEN loan_id END) AS total_unit_errors
FROM {{ ref('int_loans_adjusted') }}
GROUP BY scope
ORDER BY country
