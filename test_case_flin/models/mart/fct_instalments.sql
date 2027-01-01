{{ config(materialized='table', tags=['flin_evidence']) }}

WITH scenarios AS (

    SELECT
        'clean' AS scenario UNION ALL SELECT 'raw'

),

daily AS (

    SELECT
        p.loan_id,
        s.scenario,
        CASE WHEN s.scenario = 'clean' THEN p.local_day ELSE p.standard_day END AS paid_day,
        SUM(amount) AS daily_total
    FROM {{ ref('int_payment_status') }} p
    CROSS JOIN scenarios s
    WHERE (s.scenario = 'clean' AND valid = 1)
        OR (s.scenario = 'raw' AND status = 'SUCCESS' AND standard_day <= '2026-11-30')
    GROUP BY 1, 2, 3

),

running AS (

    SELECT
        *,
        SUM(daily_total) OVER (PARTITION BY loan_id, scenario ORDER BY paid_day ROWS UNBOUNDED PRECEDING) AS cumulative
    FROM daily

),

schedule AS (

    SELECT
        l.loan_id,
        l.scope,
        s.scenario,
        i,
    {% if target.type == 'sqlite' %}
        DATE(first_due_date, '+'||(i-1)||' months') AS due_day,
    {% else %}
        DATE_ADD(first_due_date, INTERVAL (i-1) MONTH) AS due_day,
    {% endif %}
        i*(CASE WHEN scenario = 'clean' THEN installment ELSE raw_installment END)
        -CASE WHEN scope = 'ID' THEN 1000 ELSE 10 END AS threshold
    FROM {{ ref('int_loans_adjusted') }} l
    CROSS JOIN scenarios s
    {% if target.type == 'sqlite' %}
    JOIN numbers ON i <= tenor_month
    {% else %}
    CROSS JOIN UNNEST(GENERATE_ARRAY(1, tenor_month)) AS i
    {% endif %}

),

alloc AS (

    SELECT
        d.loan_id,
        d.scope,
        d.scenario,
        d.i,
        d.due_day,
        d.threshold,
        MIN(r.paid_day) AS settled
    FROM schedule d
    LEFT JOIN running r ON r.loan_id = d.loan_id AND r.scenario = d.scenario AND r.cumulative >= d.threshold
    GROUP BY 1, 2, 3, 4, 5, 6

)

SELECT
    *,
    {{ ev_days("coalesce(settled,'2026-11-30')","due_day") }} AS late_days
FROM alloc
