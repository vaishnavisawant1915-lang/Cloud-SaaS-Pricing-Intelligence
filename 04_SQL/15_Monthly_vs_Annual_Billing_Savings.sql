-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 05: Monthly vs Annual Billing Savings

-- Business Question:
-- How much can businesses save by switching
-- from monthly billing to annual billing?

WITH billing_comparison AS (

    SELECT
        s.software_name,
        s.category,
        p.plan_id,
        p.plan_name,
        p.pricing_model,

        p.monthly_price_inr,
        p.annual_billing_monthly_price_inr,

        p.monthly_price_inr * 12
            AS yearly_cost_monthly_billing,

        p.annual_billing_monthly_price_inr * 12
            AS yearly_cost_annual_billing

    FROM pricing_plans p

    JOIN software_master s
        ON p.software_id = s.software_id

    WHERE p.pricing_model IN ('Per User', 'Per Seat')
      AND p.monthly_price_inr > 0
      AND p.annual_billing_monthly_price_inr > 0
),

savings_analysis AS (

    SELECT
        *,

        yearly_cost_monthly_billing -
        yearly_cost_annual_billing
            AS annual_savings_inr,

        ROUND(
            100.0 *
            (
                yearly_cost_monthly_billing -
                yearly_cost_annual_billing
            ) /
            NULLIF(yearly_cost_monthly_billing, 0),
            2
        ) AS savings_percent

    FROM billing_comparison
)

SELECT
    software_name,
    category,
    plan_name,
    pricing_model,

    ROUND(yearly_cost_monthly_billing, 2)
        AS yearly_cost_monthly_billing,

    ROUND(yearly_cost_annual_billing, 2)
        AS yearly_cost_annual_billing,

    ROUND(annual_savings_inr, 2)
        AS annual_savings_inr,

    savings_percent,

    CASE
        WHEN annual_savings_inr > 0
            THEN 'Annual Billing Cheaper'

        WHEN annual_savings_inr = 0
            THEN 'No Price Difference'

        ELSE 'Monthly Billing Cheaper'

    END AS billing_recommendation,

    DENSE_RANK() OVER (
        ORDER BY annual_savings_inr DESC
    ) AS savings_rank

FROM savings_analysis

ORDER BY savings_rank, software_name, plan_name;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. A total of 14 comparable pricing plans were
   evaluated for monthly and annual billing savings.

2. Annual billing is cheaper for 13 out of 14 plans,
   representing 92.86% of comparable plans.

3. Freshsales Enterprise provides the highest absolute
   annual savings of INR 11,760 per user.

4. Grammarly Plus provides the highest percentage
   savings of 60.80%, equivalent to INR 7,296
   per user annually.

5. Zoho CRM Professional offers annual savings
   of INR 8,400 per user, equivalent to 33.33%.

6. Salesforce Starter Suite has no price difference
   between monthly and annual billing.

7. None of the 14 comparable plans has a lower
   annualized cost under monthly billing.

BUSINESS IMPLICATION

Organizations with stable long-term software
requirements can evaluate annual subscriptions
to reduce recurring licensing expenditure.

However, monthly billing may provide greater
flexibility for short-term or uncertain requirements.

LIMITATION

Savings are calculated per user or seat per year,
not for the entire organization.

Actual savings depend on licensing conditions,
promotional offers, taxes, exchange rates and
subscription commitment requirements.

Only plans with positive and comparable monthly
and annual billing prices are included.
*/