WITH loan_options AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY case_id
            ORDER BY CASE WHEN verdict = 'OK' THEN 0 ELSE 1 END, tenor
        ) AS rn
    FROM {{ ref('int_debt_options') }}

)

SELECT
    case_id,
    currency,
    CASE WHEN verdict = 'OK' THEN principal END AS principal,
    CASE WHEN verdict = 'OK' THEN tenor END AS tenor,
    CASE WHEN verdict = 'OK' THEN installment END AS installment,
    foir_before,
    CASE WHEN verdict = 'OK' THEN foir_after END AS foir_after,
    verdict
FROM loan_options
WHERE rn = 1
ORDER BY case_id
