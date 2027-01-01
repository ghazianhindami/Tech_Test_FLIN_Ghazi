SELECT
    COUNT(DISTINCT payment_id) AS reversed_payments
FROM {{ ref('int_payment_status') }}
WHERE reversed_flag = 1
