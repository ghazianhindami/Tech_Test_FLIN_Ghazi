{{config(materialized='table')}}

WITH source_data AS (
    SELECT 
        cast(lead_id AS STRING) AS lead_id,
        cast(created_at AS TIMESTAMP) AS created_at,
        cast(trim(lower(full_name)) AS STRING) AS full_name,
        REGEXP_REPLACE(
            CAST(phone AS STRING),
            r'[^0-9+]',
            ''
        ) AS phone,
        cast(email AS STRING) AS email,
        cast(source_channel AS STRING) AS source_channel,
        cast(country AS STRING) AS country,
        cast(employer_name AS STRING) AS employer_name,
        cast(lower(stated_income) AS STRING) AS stated_income,
        cast(lead_status AS STRING) AS lead_status
    FROM {{ source('flin', 'crm_leads') }}
),

normalized_phone AS (
    SELECT
        * EXCEPT(phone, full_name),
        CASE
            WHEN country IN ('PH', 'PHL', 'PHILIPPINES') THEN
                CASE
                    WHEN phone LIKE '09%' THEN CONCAT('+63', SUBSTRING(phone, 2))
                    WHEN phone LIKE '9%' THEN CONCAT('+63', phone)
                    WHEN phone LIKE '+639%' THEN phone
                    WHEN phone LIKE '639%' THEN CONCAT('+', phone)
                    ELSE NULL
                END
            WHEN country IN ('ID', 'INA', 'INDONESIA') THEN
                CASE
                    WHEN phone LIKE '08%' THEN CONCAT('+62', SUBSTRING(phone, 2))
                    WHEN phone LIKE '8%' THEN CONCAT('+62', phone)
                    WHEN phone LIKE '+628%' THEN phone
                    WHEN phone LIKE '628%' THEN CONCAT('+', phone)
                    ELSE NULL
                END
            ELSE NULL
        END AS normalized_phone,
        TRIM(
            REGEXP_REPLACE(
                REGEXP_REPLACE(
                    LOWER(TRIM(full_name)),
                    r'^(bpk|bapak|ibu|bu|pak|mr.|mrs.|ms.)\.?\s+',
                    ''
                ),
                r'\s+',
                ' '
            )
        ) AS full_name
    FROM source_data
),

normalize_stated_income AS (
    SELECT
        * EXCEPT(stated_income),
        CASE
            -- Missing value
            WHEN stated_income IS NULL
                OR stated_income IN ('', 'null')
                THEN NULL

            -- Plain number: 11630000
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^\d+(\.\d+)?$'
            )
                THEN SAFE_CAST(stated_income AS NUMERIC)

            -- Thousands: 30k, 30.5k, 30,5k
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^\d+([.,]\d{1,2})?\s*k$'
            )
                THEN SAFE_CAST(
                    REPLACE(
                        REGEXP_REPLACE(stated_income, r'\s*k$', ''),
                        ',', '.'
                    ) AS NUMERIC
                ) * 1000

            -- Millions: 11,6 jt, 11.6m, 11 juta
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^\d+([.,]\d{1,2})?\s*(jt|juta|m)$'
            )
                THEN SAFE_CAST(
                    REPLACE(
                        REGEXP_REPLACE(
                            stated_income,
                            r'\s*(jt|juta|m)$',
                            ''
                        ),
                        ',', '.'
                    ) AS NUMERIC
                ) * 1000000

            -- IDR: Rp 13.390.000
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^rp\.?\s*\d{1,3}(\.\d{3})+$'
            )
                THEN SAFE_CAST(
                    REGEXP_REPLACE(stated_income, r'[^0-9]', '')
                    AS NUMERIC
                )
            
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^rp \.?\s*\d{1,3}(\.\d{3})+$'
            )
                THEN SAFE_CAST(
                    REGEXP_REPLACE(stated_income, r'[^0-9]', '')
                    AS NUMERIC
                )

            -- PHP: PHP 46,600
            WHEN REGEXP_CONTAINS(
                stated_income,
                r'^php\s*\d{1,3}(,\d{3})+$'
            )
                THEN SAFE_CAST(
                    REGEXP_REPLACE(stated_income, r'[^0-9]', '')
                    AS NUMERIC
                )

            ELSE NULL

        END AS normalized_stated_income
    FROM normalized_phone
)

SELECT 
    * EXCEPT(normalized_stated_income, normalized_phone),
    normalized_stated_income AS stated_income,
    normalized_phone AS phone
FROM normalize_stated_income