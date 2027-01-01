{{ config(materialized='table', tags=['flin_evidence']) }}

-- OVO times are assumed to be WIB despite the Z suffix. Keep both dates for review.
WITH ranked AS (

    SELECT
        p.*,
        l.scope,
        ROW_NUMBER() OVER (PARTITION BY p.payment_id ORDER BY p.ingested_at, p.loan_id, p.amount, p.status, p.paid_at_utc) AS copy_no,
        {{ ev_day('p.paid_at_utc','l.scope') }} AS standard_day,
        {{ ev_day('p.paid_at_utc','l.scope','p.channel') }} AS local_day
    FROM {{ ref('stg_payments') }} p
    LEFT JOIN {{ ref('int_loans_adjusted') }} l ON l.loan_id = p.loan_id

),

cancellations AS (

    SELECT DISTINCT
        reversal_of
    FROM ranked
    WHERE status = 'REVERSAL' AND copy_no = 1 AND local_day <= '2026-11-30'

)

SELECT
    p.*,
    CASE WHEN c.reversal_of IS NOT NULL AND p.status = 'SUCCESS' THEN 1 ELSE 0 END AS reversed_flag,
    CASE WHEN p.status = 'SUCCESS' AND p.copy_no = 1 AND c.reversal_of IS NULL
    AND p.local_day <= '2026-11-30' THEN 1 ELSE 0 END AS valid
FROM ranked p
LEFT JOIN cancellations c ON p.payment_id = c.reversal_of
