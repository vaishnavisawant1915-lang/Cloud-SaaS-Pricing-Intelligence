-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Data Import Validation
-- Verify Pricing Plans Data

-- Check total number of pricing plans
SELECT COUNT(*) AS total_pricing_plans
FROM pricing_plans;

-- Check unique pricing plans and software
SELECT
    COUNT(DISTINCT plan_id) AS unique_plans,
    COUNT(DISTINCT software_id) AS unique_software
FROM pricing_plans;

-- Display all imported pricing plans
SELECT *
FROM pricing_plans
ORDER BY plan_id;