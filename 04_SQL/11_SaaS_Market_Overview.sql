-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 01: SaaS Market Overview

-- Business Question:
-- Which software categories have the highest number
-- of software products and pricing plans?

SELECT
    s.category,
    COUNT(DISTINCT s.software_id) AS total_software,
    COUNT(p.plan_id) AS total_pricing_plans,

    ROUND(
        COUNT(p.plan_id)::NUMERIC /
        NULLIF(COUNT(DISTINCT s.software_id), 0),
        2
    ) AS avg_plans_per_software,

    ROUND(
        100.0 * COUNT(p.plan_id) /
        NULLIF(
            SUM(COUNT(p.plan_id)) OVER (), 0
        ),
        2
    ) AS plan_share_percent

FROM software_master s

LEFT JOIN pricing_plans p
    ON s.software_id = p.software_id

GROUP BY s.category

ORDER BY total_pricing_plans DESC,
         s.category;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. The dataset covers 30 SaaS products and 122 pricing
   plans across eight software categories.

2. Project Management has the highest representation,
   with 5 software products and 22 pricing plans,
   accounting for 18.03% of all collected plans.

3. Design has the highest average number of pricing
   plans per software product (5.67), indicating greater
   pricing tier variety within the collected sample.

4. Communication has the lowest number of pricing
   plans, with 9 plans across 3 software products.

5. Project Management, CRM and Design collectively
   account for 46.72% of the collected pricing plans.

BUSINESS IMPLICATION

These findings help prioritize categories for detailed
pricing comparisons and cost optimization analysis.

LIMITATION

The findings represent the collected SaaS dataset,
not the entire global SaaS market.
*/