-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 06: Promotional Pricing Analysis

-- Business Question:
-- Which plans offer promotional pricing and what
-- is the potential cost increase after promotions?

WITH promotional_plans AS (

    SELECT
        s.software_name,
        s.category,
        p.plan_id,
        p.plan_name,
        p.pricing_model,

        p.annual_billing_monthly_price_inr
            AS promotional_monthly_price_inr,

        p.regular_annual_monthly_price_inr
            AS regular_monthly_price_inr,

        p.pricing_notes

    FROM pricing_plans p

    JOIN software_master s
        ON p.software_id = s.software_id

    WHERE p.has_promotional_pricing = TRUE
      AND p.annual_billing_monthly_price_inr >= 0
      AND p.regular_annual_monthly_price_inr >
          p.annual_billing_monthly_price_inr
),

promotion_analysis AS (

    SELECT
        *,

        regular_monthly_price_inr -
        promotional_monthly_price_inr
            AS monthly_promotional_savings,

        ROUND(
            100.0 *
            (
                regular_monthly_price_inr -
                promotional_monthly_price_inr
            ) /
            NULLIF(regular_monthly_price_inr, 0),
            2
        ) AS promotional_discount_percent,

        ROUND(
            100.0 *
            (
                regular_monthly_price_inr -
                promotional_monthly_price_inr
            ) /
            NULLIF(promotional_monthly_price_inr, 0),
            2
        ) AS potential_price_increase_percent

    FROM promotional_plans
)

SELECT
    software_name,
    category,
    plan_id,
    plan_name,
    pricing_model,

    ROUND(promotional_monthly_price_inr, 2)
        AS promotional_monthly_price_inr,

    ROUND(regular_monthly_price_inr, 2)
        AS regular_monthly_price_inr,

    ROUND(monthly_promotional_savings, 2)
        AS monthly_promotional_savings_inr,

    promotional_discount_percent,

    potential_price_increase_percent,

    DENSE_RANK() OVER (
        ORDER BY promotional_discount_percent DESC
    ) AS discount_rank,

    pricing_notes

FROM promotion_analysis

ORDER BY discount_rank, software_name, plan_name;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. Six promotional pricing plans were identified
   across three software products, representing
   4.92% of the collected pricing plans.

2. Slack Pro and Business+ offer the highest
   promotional discount of 55%.

3. Slack subscription prices could increase by
   122.22% if they return to the recorded
   regular pricing.

4. Google Workspace Base offers a promotional
   discount of 50%, with a potential price
   increase of 100% after the promotion.

5. Google Workspace Standard offers a discount
   of 20%.

6. Monday.com Standard and Pro offer discounts
   of 14.29% and 13.64%, respectively.

BUSINESS IMPLICATION

Organizations should evaluate both promotional
and regular subscription prices when preparing
long-term software budgets.

Temporary discounts may reduce initial expenditure
but can create higher future subscription costs.

LIMITATION

Promotional duration, eligibility requirements,
renewal conditions and minimum seat commitments
must be verified with the software provider.

Potential price increases are scenario estimates,
not guaranteed renewal prices.

Promotional savings should not be treated as
permanent annual savings.
*/