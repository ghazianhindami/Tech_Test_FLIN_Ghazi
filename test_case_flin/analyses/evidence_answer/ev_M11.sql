SELECT
    COUNT(*) - COUNT(DISTINCT payment_id) AS duplicate_rows
FROM {{ ref('stg_payments') }}
