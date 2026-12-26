-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Database Relationship Validation

WITH validation AS (

    -- Check pricing plans without matching software
    SELECT
        'Orphan Pricing Plans' AS validation_check,
        COUNT(*) AS actual_value,
        0 AS expected_value
    FROM pricing_plans p
    LEFT JOIN software_master s
        ON p.software_id = s.software_id
    WHERE s.software_id IS NULL

    UNION ALL

    -- Check simulations without matching pricing plans
    SELECT
        'Orphan Simulation Plans',
        COUNT(*),
        0
    FROM team_cost_simulation t
    LEFT JOIN pricing_plans p
        ON t.plan_id = p.plan_id
    WHERE p.plan_id IS NULL

    UNION ALL

    -- Check simulations without matching software
    SELECT
        'Orphan Simulation Software',
        COUNT(*),
        0
    FROM team_cost_simulation t
    LEFT JOIN software_master s
        ON t.software_id = s.software_id
    WHERE s.software_id IS NULL

    UNION ALL

    -- Check inconsistent software IDs
    SELECT
        'Software ID Mismatch',
        COUNT(*),
        0
    FROM team_cost_simulation t
    JOIN pricing_plans p
        ON t.plan_id = p.plan_id
    WHERE t.software_id <> p.software_id

    UNION ALL

    -- Verify total database records
    SELECT
        'Total Database Records',
        (SELECT COUNT(*) FROM software_master) +
        (SELECT COUNT(*) FROM pricing_plans) +
        (SELECT COUNT(*) FROM team_cost_simulation) +
        (SELECT COUNT(*) FROM data_quality_report) +
        (SELECT COUNT(*) FROM simulation_quality_report),
        482
)

SELECT
    validation_check,
    actual_value,
    expected_value,
    CASE
        WHEN actual_value = expected_value
        THEN 'PASSED'
        ELSE 'FAILED'
    END AS status
FROM validation;