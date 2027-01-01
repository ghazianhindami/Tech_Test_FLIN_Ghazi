SELECT
    SUM(policy_override) AS total_policy_overrides
FROM {{ ref('int_application_override') }}
