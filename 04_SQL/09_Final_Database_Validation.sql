-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Final Data Import Validation

-- 1. Verify record counts of all tables

SELECT 'software_master' AS table_name,
       COUNT(*) AS total_records
FROM software_master

UNION ALL

SELECT 'pricing_plans', COUNT(*)
FROM pricing_plans

UNION ALL

SELECT 'team_cost_simulation', COUNT(*)
FROM team_cost_simulation

UNION ALL

SELECT 'data_quality_report', COUNT(*)
FROM data_quality_report

UNION ALL

SELECT 'simulation_quality_report', COUNT(*)
FROM simulation_quality_report;


-- 2. Verify total imported records

SELECT
    (SELECT COUNT(*) FROM software_master) +
    (SELECT COUNT(*) FROM pricing_plans) +
    (SELECT COUNT(*) FROM team_cost_simulation) +
    (SELECT COUNT(*) FROM data_quality_report) +
    (SELECT COUNT(*) FROM simulation_quality_report)
    AS total_database_records;


-- 3. Validate both quality reports

WITH combined_quality AS (
    SELECT validation_check, status
    FROM data_quality_report

    UNION ALL

    SELECT validation_check, status
    FROM simulation_quality_report
)

SELECT
    COUNT(*) AS total_checks,
    COUNT(*) FILTER (
        WHERE status = 'PASSED'
    ) AS passed_checks,
    COUNT(*) FILTER (
        WHERE status = 'FAILED'
    ) AS failed_checks,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE status = 'PASSED'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS success_rate_percent
FROM combined_quality;