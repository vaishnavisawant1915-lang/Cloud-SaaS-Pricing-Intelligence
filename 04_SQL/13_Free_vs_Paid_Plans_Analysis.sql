-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 03: Free vs Paid Plans

-- Business Question:
-- How are free, paid and custom pricing plans
-- distributed across software categories?

WITH classified_plans AS (

    SELECT
        s.category,
        p.software_id,
        p.plan_id,

        CASE
            WHEN p.pricing_model = 'Free'
                THEN 'Free'

            WHEN p.pricing_model = 'Custom'
                THEN 'Custom'

            WHEN p.monthly_price_inr > 0
                OR p.annual_billing_monthly_price_inr > 0
                THEN 'Paid'

            ELSE 'Other / Unverified'

        END AS plan_type

    FROM pricing_plans p

    JOIN software_master s
        ON p.software_id = s.software_id
)

SELECT
    category,

    COUNT(DISTINCT software_id) AS total_software,

    COUNT(*) AS total_plans,

    COUNT(*) FILTER (
        WHERE plan_type = 'Free'
    ) AS free_plans,

    COUNT(*) FILTER (
        WHERE plan_type = 'Paid'
    ) AS paid_plans,

    COUNT(*) FILTER (
        WHERE plan_type = 'Custom'
    ) AS custom_plans,

    COUNT(*) FILTER (
        WHERE plan_type = 'Other / Unverified'
    ) AS unverified_plans,

    COUNT(DISTINCT software_id) FILTER (
        WHERE plan_type = 'Free'
    ) AS software_with_free_plan,

    ROUND(
        100.0 * COUNT(DISTINCT software_id) FILTER (
            WHERE plan_type = 'Free'
        ) / NULLIF(COUNT(DISTINCT software_id), 0),
        2
    ) AS free_plan_availability_percent

FROM classified_plans

GROUP BY category

ORDER BY free_plan_availability_percent DESC,
         category;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. Out of 122 pricing plans, 85 are classified as paid,
   23 as free, 12 as custom and 2 as unverified.

2. Paid plans represent 69.67% of the collected plans,
   while free plans account for 18.85%.

3. All sampled software products in AI Tools, Design,
   Development and Project Management offer at least
   one free plan.

4. Communication has a free plan availability rate
   of 66.67%.

5. CRM and Productivity each have a free plan
   availability rate of 50%.

6. Cloud Storage has the lowest free plan availability
   rate of 33.33%.

7. CRM has the highest number of paid plans (15),
   followed by Design (14).

8. Two plans require further pricing verification:
   one in CRM and one in Project Management.

BUSINESS IMPLICATION

Startups and small businesses can evaluate free plans
to reduce initial software expenditure before
upgrading to paid subscriptions.

LIMITATION

Free plans may have restrictions on users, storage,
features and usage. Free availability does not
necessarily indicate suitability for business needs.

Paid classification is based on available positive
monthly-equivalent prices. Custom and unverified
pricing require additional verification.
*/