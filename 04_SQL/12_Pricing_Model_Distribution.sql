-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 02: Pricing Model Distribution

-- Business Question:
-- Which pricing models are most commonly used
-- across the collected SaaS products?

SELECT
    COALESCE(pricing_model, 'Unknown') AS pricing_model,

    COUNT(*) AS total_plans,

    COUNT(DISTINCT software_id) AS total_software,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS plan_share_percent,

    DENSE_RANK() OVER (
        ORDER BY COUNT(*) DESC
    ) AS pricing_model_rank

FROM pricing_plans

GROUP BY COALESCE(pricing_model, 'Unknown')

ORDER BY pricing_model_rank, pricing_model;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. Eight distinct pricing models were identified
   across 122 SaaS pricing plans.

2. Per User pricing is the dominant model, representing
   69 plans (56.56%) across 27 software products.

3. Free plans account for 18.85% of all pricing plans.
   A total of 23 out of 30 software products offer
   at least one free plan.

4. Per User and Per Seat pricing collectively represent
   63.93% of the collected pricing plans, highlighting
   the importance of team-size-based cost analysis.

5. Custom pricing accounts for 12 plans across
   11 software products.

6. Annual Tier Based and Usage Based pricing are
   the least represented models, with one plan each.

BUSINESS IMPLICATION

Organizations should evaluate team size, licensing
requirements and billing structures before selecting
a SaaS subscription.

LIMITATION

Custom pricing requires vendor quotations.
Pricing model frequency does not indicate revenue,
customer adoption or global market share.
*/