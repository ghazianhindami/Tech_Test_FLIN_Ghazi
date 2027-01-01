{{ config(materialized='view') }}

SELECT
    file_name,
    app_id,
    ocr_income,
    ocr_obligations,
    ocr_corrected
FROM {{ source('flin_python', 'ocr_documents') }}
