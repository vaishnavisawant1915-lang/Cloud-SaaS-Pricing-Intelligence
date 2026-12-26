-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Data Import Validation
-- Verify Team Cost Simulation Data

-- Check total records and unique plans
SELECT
    COUNT(*) AS total_simulations,
    COUNT(DISTINCT plan_id) AS unique_plans,
    COUNT(DISTINCT team_size) AS unique_team_sizes
FROM team_cost_simulation;

-- Check records for each team size
SELECT
    team_size,
    COUNT(*) AS total_plans
FROM team_cost_simulation
GROUP BY team_size
ORDER BY team_size;

-- Check plan eligibility distribution
SELECT
    eligibility_status,
    COUNT(*) AS total_records
FROM team_cost_simulation
GROUP BY eligibility_status;

-- Display all simulation records
SELECT *
FROM team_cost_simulation
ORDER BY plan_id, team_size;