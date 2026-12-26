-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Final Dashboard Views Validation
-- Purpose: Verify dashboard-ready SQL views

WITH view_validation AS (

    SELECT
        'vw_pricing_overview' AS view_name,
        COUNT(*) AS actual_records,
        122 AS expected_records
    FROM vw_pricing_overview

    UNION ALL

    SELECT
        'vw_category_summary',
        COUNT(*),
        8
    FROM vw_category_summary

    UNION ALL

    SELECT
        'vw_billing_savings',
        COUNT(*),
        14
    FROM vw_billing_savings

    UNION ALL

    SELECT
        'vw_team_cost_analysis',
        COUNT(*),
        310
    FROM vw_team_cost_analysis

    UNION ALL

    SELECT
        'vw_affordable_plans',
        COUNT(*),
        91
    FROM vw_affordable_plans

    UNION ALL

    SELECT
        'vw_cost_optimization',
        COUNT(*),
        25
    FROM vw_cost_optimization

    UNION ALL

    SELECT
        'vw_data_quality',
        COUNT(*),
        20
    FROM vw_data_quality
)

SELECT
    view_name,
    actual_records,
    expected_records,

    CASE
        WHEN actual_records = expected_records
            THEN 'PASSED'
        ELSE 'FAILED'
    END AS validation_status

FROM view_validation

ORDER BY view_name;