{{ config(materialized='view') }}

SELECT
    app_id,
    nik_hash,
    platform_name,
    loan_date,
    outstanding
FROM {{ source('flin','afpi_p2') }}
