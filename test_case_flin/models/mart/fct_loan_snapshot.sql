{{ config(materialized='table', tags=['flin_evidence']) }}

WITH loan_totals AS (

    SELECT
        scope,
        scenario,
        loan_id,
        MAX(CASE WHEN settled IS NULL THEN 1 ELSE 0 END) AS active,
        MAX(CASE WHEN settled IS NULL AND late_days > 0 THEN late_days ELSE 0 END) AS dpd,
        MAX(CASE WHEN i = 6 AND due_day <= '2026-10-31' THEN 1 ELSE 0 END) AS mature,
        MAX(CASE WHEN i <= 6 AND late_days >= 30 THEN 1 ELSE 0 END) AS ever_late
    FROM {{ ref('fct_instalments') }}
    GROUP BY 1, 2, 3

)

SELECT
    *,
    CASE WHEN mature = 1 THEN ever_late END AS bad6,
    CASE WHEN dpd = 0 THEN 'M14a' WHEN dpd < 30 THEN 'M14b' WHEN dpd < 60 THEN 'M14c'
    WHEN dpd < 90 THEN 'M14d' ELSE 'M14e' END AS bucket
FROM loan_totals
