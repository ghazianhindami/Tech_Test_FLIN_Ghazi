SELECT
    COUNT(*) AS total_income_mismatch
FROM {{ ref('int_ocr_reconciliation') }}
WHERE income_check = 'different'
