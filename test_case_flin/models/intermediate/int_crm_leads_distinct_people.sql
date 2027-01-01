WITH valid_leads AS (

    SELECT
        lead_id,
        country,
        full_name,
        phone,
        email,
        created_at
    FROM {{ ref('int_crm_leads_exc_test') }}

),


customer_identity AS (

    SELECT
        *,

        CASE
            WHEN NULLIF(phone, '') IS NOT NULL
                AND NULLIF(full_name, '') IS NOT NULL
            THEN TO_HEX(
                SHA256(
                    CONCAT(
                        country, '|',
                        phone, '|',
                        full_name
                    )
                )
            )
            ELSE NULL
        END AS customer_id

    FROM valid_leads

)

SELECT *
FROM customer_identity