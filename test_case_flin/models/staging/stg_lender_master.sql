{{ config(materialized='view') }}

SELECT
    lender_id,
    canonical_name,
    afpi_platform_name,
    known_aliases
FROM {{ source('flin','lender_master') }}
