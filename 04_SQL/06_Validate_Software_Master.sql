-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: Data Import Validation
-- Verify Software Master Data

-- Check total number of records
SELECT COUNT(*) AS total_software
FROM software_master;

-- Display all imported records
SELECT *
FROM software_master
ORDER BY software_id;