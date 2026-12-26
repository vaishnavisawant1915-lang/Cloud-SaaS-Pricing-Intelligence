-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 04: Category-wise Pricing Comparison

-- Business Question:
-- Which software categories have the highest and
-- lowest published per-user subscription prices?

WITH comparable_plans AS (

    SELECT
        s.category,
        p.software_id,
        p.plan_id,
        p.monthly_price_inr,
        p.annual_billing_monthly_price_inr

    FROM pricing_plans p

    JOIN software_master s
        ON p.software_id = s.software_id

    WHERE p.pricing_model IN ('Per User', 'Per Seat')
      AND p.monthly_price_inr > 0
      AND p.annual_billing_monthly_price_inr > 0
)

SELECT
    category,

    COUNT(DISTINCT software_id) AS total_software,

    COUNT(*) AS comparable_plans,

    ROUND(
        MIN(monthly_price_inr), 2
    ) AS min_monthly_price_inr,

    ROUND(
        AVG(monthly_price_inr), 2
    ) AS avg_monthly_price_inr,

    ROUND(
        MAX(monthly_price_inr), 2
    ) AS max_monthly_price_inr,

    ROUND(
        (
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY monthly_price_inr
            )
        )::NUMERIC, 2
    ) AS median_monthly_price_inr,

    ROUND(
        AVG(annual_billing_monthly_price_inr), 2
    ) AS avg_annual_billing_monthly_inr,

    DENSE_RANK() OVER (
        ORDER BY AVG(monthly_price_inr) DESC
    ) AS pricing_rank

FROM comparable_plans

GROUP BY category

ORDER BY pricing_rank, category;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. A total of 14 comparable pricing plans across
   four software categories were identified.

2. CRM has the highest average monthly subscription
   price of INR 2,814.63 and a median of INR 2,625.

3. AI Tools rank second, with an average monthly
   subscription price of INR 1,699.50.

4. Productivity has an average monthly subscription
   price of INR 1,620.

5. Project Management has the lowest average monthly
   subscription price of INR 832.50.

6. The highest individual monthly price is INR 5,879
   in CRM, while the lowest is INR 540 in
   Project Management.

7. All four comparable categories have lower average
   monthly-equivalent prices under annual billing.

BUSINESS IMPLICATION

Organizations can use category-level pricing benchmarks
to estimate subscription budgets and evaluate potential
savings from annual billing.

LIMITATION

Only 14 plans have comparable positive monthly and
annual billing prices under Per User or Per Seat models.

The remaining categories are excluded because they do
not meet the selected comparison criteria.

Results are based on collected subscription prices
and the assumed currency conversion rate, rather than
actual customer expenditure.

Small sample sizes limit category-wide conclusions.
*/