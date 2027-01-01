{{ config(materialized='view') }}

SELECT
    request_id,
    facility_index,
    creditor_name,
    facility_type,
    opened,
    outstanding
FROM {{ source('ev_bureau_input','clik_facilities') }}
