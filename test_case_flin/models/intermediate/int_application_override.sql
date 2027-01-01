{{ config(materialized='table', tags=['flin_evidence']) }}

SELECT
    app_id,
    country AS scope,
    national_id_hash,
    requested_amount,
    final_decision, system_recommendation, evidence_grade, override_flag,
    CASE WHEN final_decision = 'APPROVE' AND
    (system_recommendation IN ('REFER_MN', 'DECLINE')
    OR (system_recommendation = 'REFER' AND evidence_grade IN ('E3', 'E4')))
    THEN 1 ELSE 0 END AS policy_override
FROM {{ ref('stg_application') }}
