{{config(materialized='table')}}

WITH source_data AS (
    SELECT 
        cast(payment_id AS STRING) AS payment_id,
        cast(loan_id AS STRING) AS loan_id,
        cast(amount AS NUMERIC) AS amount,
        cast(paid_at_utc AS TIMESTAMP) AS paid_at_utc,
        cast(currency AS STRING) AS currency,
        cast(channel AS STRING) AS channel,
        cast(reversal_of AS STRING) AS reversal_of,
        cast(ingested_at AS TIMESTAMP) AS ingested_at,
        cast(status AS STRING) AS status
    FROM {{ source('flin', 'payments') }}
)

SELECT *
FROM source_data