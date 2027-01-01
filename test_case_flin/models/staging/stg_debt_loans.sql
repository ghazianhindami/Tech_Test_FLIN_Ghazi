{{ config(materialized='view') }}

SELECT
    case_id,
    loan_ref,
    dpd,
    monthly_payment,
    outstanding,
    remaining_months,
    monthly_cost,
    annual_cost,
    payoff,
    reason,
    eligible
FROM {{ source('flin_python', 'debt_reco_loans') }}
