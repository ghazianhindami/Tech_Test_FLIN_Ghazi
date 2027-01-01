{{config(
    materialized='table'
)}}

WITH source_data AS (

    SELECT
        *,
        LOWER(TRIM(COALESCE(email, ''))) AS email_clean,
        LOWER(TRIM(COALESCE(full_name, ''))) AS full_name_clean
    FROM {{ ref('stg_crm_leads') }}

),

flagging AS (

    SELECT
        *,

        -- Identify internal QA email
        REGEXP_CONTAINS(
            email_clean,
            r'^qa\.(flin|ph)\+\d+@flin\.co\.id$'
        ) AS is_qa_email,

        -- Identify dummy email
        email_clean IN (
            'a@a.com',
            'asdf@gmail.com',
            'test@test.com'
        ) AS is_dummy_email,

        -- Identify testing name
        REGEXP_CONTAINS(
            full_name_clean,
            r'\b(test|testing|dummy|qa|asdf|qwerty)\b'
        ) AS is_test_name

    FROM source_data

),

classified AS (

    SELECT
        *,
        (
            is_qa_email
            OR is_dummy_email
            OR is_test_name
        ) AS is_test_record

    FROM flagging

),

result AS (
SELECT
    * EXCEPT(email_clean, full_name_clean, is_qa_email, is_dummy_email, is_test_name, is_test_record),
    CASE
        WHEN is_test_record THEN 'test'
        ELSE 'non-test'
    END AS record_type
FROM classified )

SELECT * except(record_type)
FROM result
where record_type = 'non-test'