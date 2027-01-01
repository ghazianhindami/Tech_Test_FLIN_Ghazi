{{config(materialized='table')}}

WITH source_data AS (
    SELECT 
        cast(loan_id AS STRING) AS loan_id,
        cast(app_id AS STRING) AS app_id,
        cast(country AS STRING) AS country,
        cast(currency AS STRING) AS currency,
        cast(disbursed_at AS TIMESTAMP) AS disbursed_at,
        cast(principal AS INTEGER) AS principal,
        cast(tenor_months AS INTEGER) AS tenor_month,
        cast(monthly_rate AS NUMERIC) AS monthly_rate,
        cast(installment AS INTEGER) AS installment,
        cast(first_due_date AS DATE) AS first_due_date,
        cast(settlement_mode AS STRING) AS settlement_mode,
        cast(lms_source AS STRING) AS lms_source    
    FROM {{ source('flin', 'loans') }}
)

SELECT *
FROM source_data