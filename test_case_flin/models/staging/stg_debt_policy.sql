{{ config(materialized='view') }}

SELECT
    c.case_id,
    p.currency,
    c.income,
    c.fixed_pay,
    p.tenor,
    p.monthly_rate,
    p.fee_rate,
    p.round_unit,
    p.max_foir,
    p.max_multiple
FROM {{ source('flin_python', 'debt_reco_cases') }} c
JOIN {{ source('flin_python', 'debt_reco_policy') }} p
    ON c.country = p.country
