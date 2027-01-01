{{ config(materialized='view') }}

SELECT
    request_id,
    app_id,
    nik_hash
FROM {{ source('flin','clik_requests') }}
