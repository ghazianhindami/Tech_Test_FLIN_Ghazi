SELECT
    scope AS country,
    AVG(CASE WHEN settled <= due_day THEN 1.0 ELSE 0.0 END) AS on_time_rate
FROM {{ ref('fct_instalments') }}
WHERE scenario = 'clean'
    AND due_day >= '2026-10-01'
    AND due_day < '2026-11-01'
GROUP BY scope
ORDER BY country
