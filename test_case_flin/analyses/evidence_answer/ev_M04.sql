WITH shared_phone AS (

    SELECT
        country,
        phone
    FROM {{ ref('int_crm_leads_distinct_people') }}
    WHERE phone IS NOT NULL
    GROUP BY country, phone
    HAVING COUNT(DISTINCT customer_id) > 1

)

SELECT
    country,
    COUNT(*) AS total_shared_phone_numbers
FROM shared_phone
GROUP BY country
ORDER BY country
