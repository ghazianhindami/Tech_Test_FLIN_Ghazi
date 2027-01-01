{{ config(materialized='table', tags=['flin_evidence']) }}

SELECT
    d.*,
    a.net_income,
    a.existing_obligations,
    CASE WHEN a.app_id IS NULL OR a.net_income IS NULL THEN 'unresolved'
    WHEN d.ocr_income <> a.net_income THEN 'different' ELSE 'equal' END AS income_check,
    CASE WHEN d.ocr_obligations <> a.existing_obligations THEN 1 ELSE 0 END AS obligation_diff
FROM {{ ref('stg_ocr_documents') }} d
LEFT JOIN {{ ref('stg_application') }} a ON d.app_id = a.app_id
