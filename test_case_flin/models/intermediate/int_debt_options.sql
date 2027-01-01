{{ config(materialized='table', tags=['flin_evidence']) }}

WITH sums AS (

    SELECT
        case_id,
        SUM(monthly_payment) AS old_pay,
        SUM(CASE WHEN eligible = 1 THEN payoff ELSE 0 END) AS payoff_total,
        SUM(CASE WHEN eligible = 0 THEN monthly_payment ELSE 0 END) AS retained_pay,
        MAX(CASE WHEN dpd BETWEEN 1 AND 89 THEN 1 ELSE 0 END) AS arrears
    FROM {{ ref('stg_debt_loans') }}
    GROUP BY case_id

),

principals AS (

    SELECT
        g.*,
        s.old_pay,
        s.retained_pay,
        s.arrears,
        s.payoff_total,
        ROUND(s.payoff_total*(1+g.fee_rate)/g.round_unit)*g.round_unit AS principal
    FROM {{ ref('stg_debt_policy') }} g JOIN sums s ON s.case_id = g.case_id

),

amounts AS (

    SELECT
        *,
        ROUND(principal*monthly_rate/(1-POWER(1+monthly_rate, -tenor))/round_unit)*round_unit AS installment
    FROM principals

),

ratios AS (

    SELECT
        *,
        1.0*(fixed_pay+old_pay)/income AS foir_before,
        1.0*(fixed_pay+retained_pay+installment)/income AS foir_after,
        installment*tenor-payoff_total AS total_cost
    FROM amounts

)

SELECT
    *,
    CASE WHEN arrears = 1 THEN 'Tunggakan aktif'
    WHEN principal <= 0 THEN 'Tidak ada saldo layak'
    WHEN principal > income*max_multiple THEN 'Melebihi batas pokok'
    WHEN foir_after > max_foir THEN 'FOIR terlalu tinggi' ELSE 'OK' END AS verdict
FROM ratios
