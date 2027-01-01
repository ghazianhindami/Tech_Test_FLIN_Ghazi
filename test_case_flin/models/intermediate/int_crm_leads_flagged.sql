{{ config(materialized='table', tags=['flin_evidence']) }}

SELECT
    s.lead_id,
    s.country AS scope,
    c.phone,
    c.customer_id,
    CASE WHEN c.lead_id IS NULL THEN 1 ELSE 0 END AS is_qa,
    {{ ev_day('s.created_at', 's.country') }} AS local_day
FROM {{ ref('stg_crm_leads') }} s
LEFT JOIN {{ ref('int_crm_leads_distinct_people') }} c ON c.lead_id = s.lead_id
