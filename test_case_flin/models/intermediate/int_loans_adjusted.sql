{{ config(materialized='table', tags=['flin_evidence']) }}

-- Scale check for this delivery, not a general rule for every LMS.
WITH checked AS (

    SELECT
        l.loan_id,
        l.app_id,
        l.country AS scope,
        l.tenor_month,
        l.first_due_date,
        l.principal AS raw_principal, l.installment AS raw_installment, a.requested_amount,
        CASE WHEN l.country = 'PH' AND l.principal > 10*a.requested_amount THEN 100 ELSE 1 END AS divisor
    FROM {{ ref('stg_loans') }} l
    LEFT JOIN {{ ref('int_application_override') }} a ON a.app_id = l.app_id

)

SELECT
    *,
    raw_principal/divisor AS principal,
    raw_installment/divisor AS installment
FROM checked
