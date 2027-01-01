{{ config(materialized='table', tags=['flin_evidence']) }}

-- One row per source facility. Matching never uses lender name alone.
WITH aliases AS (

    SELECT
        lender_id,
        LOWER(TRIM(canonical_name)) AS alias_name
    FROM {{ ref('stg_lender_master') }}

UNION ALL

    SELECT
        lender_id,
        LOWER(TRIM(afpi_platform_name))
    FROM {{ ref('stg_lender_master') }}

UNION ALL

    {% if target.type=='sqlite' %}
    SELECT
        lender_id,
        LOWER(TRIM(j.value))
    FROM {{ ref('stg_lender_master') }}
    CROSS JOIN json_each(known_aliases) j
    {% else %}
    SELECT
        lender_id,
        LOWER(TRIM(a))
    FROM {{ ref('stg_lender_master') }}
    CROSS JOIN UNNEST(known_aliases) a
    {% endif %}

),

lender_mapping AS (

    SELECT
        a.alias_name,
        MIN(a.lender_id) AS lender_id
    FROM aliases AS a
    WHERE a.alias_name <> ''
    GROUP BY a.alias_name
    HAVING COUNT(DISTINCT a.lender_id) = 1

),

combined AS (

    SELECT
        'CLIK' AS bureau,
        r.app_id,
        r.nik_hash,
        f.creditor_name AS lender,
        f.opened AS start_day,
        f.outstanding, f.facility_type, r.request_id, f.facility_index
    FROM {{ ref('stg_clik_facilities') }} f
    LEFT JOIN {{ ref('stg_clik_requests') }} r ON f.request_id = r.request_id

UNION ALL

    SELECT
        'AFPI',
        app_id,
        nik_hash,
        platform_name,
        loan_date,
        outstanding,
        'P2P',
        NULL,
        NULL
    FROM {{ ref('stg_afpi_p2p') }}

),

numbered AS (

    SELECT
        c.*,
        m.lender_id,
        ROW_NUMBER() OVER (PARTITION BY bureau, app_id, nik_hash, m.lender_id, start_day, facility_type
    ORDER BY outstanding, request_id, facility_index) AS seq
    FROM combined c
    LEFT JOIN lender_mapping m ON LOWER(TRIM(c.lender)) = m.alias_name

)

SELECT
    a.*,
    b.request_id AS matched_request,
    b.facility_index AS matched_index,
    b.outstanding AS clik_balance,
    CASE WHEN b.request_id IS NOT NULL THEN 1 ELSE 0 END AS overlap_flag
FROM numbered a
LEFT JOIN numbered b ON a.bureau = 'AFPI' AND b.bureau = 'CLIK' AND b.facility_type = 'P2P'
    AND a.app_id = b.app_id AND a.nik_hash = b.nik_hash AND a.lender_id = b.lender_id
    AND a.start_day = b.start_day AND a.seq = b.seq
