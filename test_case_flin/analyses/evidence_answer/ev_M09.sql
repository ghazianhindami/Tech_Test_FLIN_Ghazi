SELECT
    country,
    COUNT(DISTINCT loan_id) AS total_loans
FROM {{ ref('stg_loans') }}
GROUP BY country
ORDER BY country
