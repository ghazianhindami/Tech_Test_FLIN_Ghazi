{{config(materialized='table')}}

WITH source_data AS (
    SELECT 
        cast(app_id AS STRING) AS app_id,
        cast(lead_id AS STRING) AS lead_id,
        cast(country AS STRING) AS country,
        cast(national_id_hash AS STRING) AS national_id_hash,
        CASE country
             WHEN 'ID' THEN TIMESTAMP(applied_at, 'Asia/Jakarta')
             WHEN 'PH' THEN TIMESTAMP(applied_at, 'Asia/Manila')
        END AS applied_at,
        cast(analyst_id AS STRING) AS analyst_id,
        cast(score_version AS STRING) AS score_version,
        cast(hybrid_score AS NUMERIC) AS hybrid_score,
        cast(evidence_grade AS STRING) AS evidence_grade,
        cast(system_recommendation AS STRING) AS system_recommendation,
        cast(final_decision AS STRING) AS final_decision,
        cast(override_flag AS STRING) AS override_flag,
        cast(requested_amount AS INTEGER) AS requested_amount,
        cast(net_income AS INTEGER) AS net_income,
        cast(existing_obligations AS INTEGER) AS existing_obligations,
        cast(decision_at AS TIMESTAMP) AS decision_at,
        cast(last_status_updated_at AS TIMESTAMP) AS last_status_updated_at,
        cast(collections_flag AS STRING) AS collections_flag
    FROM {{ source('flin', 'applications') }}
)

SELECT *
FROM source_data