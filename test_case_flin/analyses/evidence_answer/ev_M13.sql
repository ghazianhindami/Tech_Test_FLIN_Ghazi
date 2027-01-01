SELECT
    scope AS country,
    SUM(amount) AS net_collections
FROM {{ ref('int_payment_status') }}
WHERE valid = 1
    AND local_day >= '2026-11-01'
    AND local_day < '2026-12-01'
GROUP BY scope
ORDER BY country
