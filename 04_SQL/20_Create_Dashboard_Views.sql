-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 10: Dashboard-Ready SQL Views

-- =============================================
-- VIEW 01: Pricing Overview
-- =============================================

CREATE OR REPLACE VIEW vw_pricing_overview AS

SELECT
    s.software_name,
    s.category,
    s.official_website,
    p.*,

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
    ON p.software_id = s.software_id;


-- =============================================
-- VIEW 02: Category Summary
-- =============================================

CREATE OR REPLACE VIEW vw_category_summary AS

SELECT
    category,

    COUNT(DISTINCT software_id)
        AS total_software,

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
        100.0 *
        COUNT(DISTINCT software_id) FILTER (
            WHERE plan_type = 'Free'
        ) /
        NULLIF(COUNT(DISTINCT software_id), 0),
        2
    ) AS free_plan_availability_percent

FROM vw_pricing_overview

GROUP BY category;


-- =============================================
-- VIEW 03: Billing Savings
-- =============================================

CREATE OR REPLACE VIEW vw_billing_savings AS

SELECT
    plan_id,
    software_id,
    software_name,
    category,
    plan_name,
    pricing_model,
    has_promotional_pricing,

    monthly_price_inr * 12
        AS yearly_cost_monthly_billing,

    annual_billing_monthly_price_inr * 12
        AS yearly_cost_annual_billing,

    (
        monthly_price_inr -
        annual_billing_monthly_price_inr
    ) * 12 AS annual_savings_inr,

    ROUND(
        100.0 *
        (
            monthly_price_inr -
            annual_billing_monthly_price_inr
        ) /
        NULLIF(monthly_price_inr, 0),
        2
    ) AS savings_percent

FROM vw_pricing_overview

WHERE pricing_model IN ('Per User', 'Per Seat')
  AND monthly_price_inr > 0
  AND annual_billing_monthly_price_inr > 0;


-- =============================================
-- VIEW 04: Team Cost Analysis
-- =============================================

CREATE OR REPLACE VIEW vw_team_cost_analysis AS

SELECT
    t.*,

    ROUND(
        estimated_annual_cost_inr / 12,
        2
    ) AS estimated_monthly_team_cost_inr,

    ROUND(
        capacity_screened_cost_inr / 12,
        2
    ) AS screened_monthly_team_cost_inr,

    ROUND(
        capacity_screened_cost_inr /
        NULLIF(team_size, 0),
        2
    ) AS screened_annual_cost_per_user

FROM team_cost_simulation t;


-- =============================================
-- VIEW 05: Affordable Plans
-- =============================================

CREATE OR REPLACE VIEW vw_affordable_plans AS

SELECT
    plan_id,
    software_id,
    software_name,
    category,
    plan_name,
    pricing_model,
    team_size,
    max_users,
    eligibility_status,
    capacity_screened_cost_inr,

    DENSE_RANK() OVER (
        PARTITION BY category, team_size
        ORDER BY capacity_screened_cost_inr ASC
    ) AS affordability_rank

FROM team_cost_simulation

WHERE capacity_screened_cost_inr IS NOT NULL
  AND capacity_screened_cost_inr >= 0;


-- =============================================
-- VIEW 06: Cost Optimization
-- =============================================

CREATE OR REPLACE VIEW vw_cost_optimization AS

WITH ranked AS (

    SELECT
        *,

        COUNT(*) OVER (
            PARTITION BY category, team_size
        ) AS available_plans,

        ROW_NUMBER() OVER (
            PARTITION BY category, team_size
            ORDER BY capacity_screened_cost_inr ASC,
                     plan_id
        ) AS cheapest_rank,

        ROW_NUMBER() OVER (
            PARTITION BY category, team_size
            ORDER BY capacity_screened_cost_inr DESC,
                     plan_id
        ) AS expensive_rank

    FROM vw_affordable_plans
)

SELECT
    c.category,
    c.team_size,
    c.available_plans,

    c.plan_id AS lowest_cost_plan_id,
    c.software_name AS lowest_cost_software,
    c.plan_name AS lowest_cost_plan,

    c.capacity_screened_cost_inr
        AS lowest_annual_cost_inr,

    e.plan_id AS highest_cost_plan_id,
    e.software_name AS highest_cost_software,
    e.plan_name AS highest_cost_plan,

    e.capacity_screened_cost_inr
        AS highest_annual_cost_inr,

    ROUND(
        e.capacity_screened_cost_inr -
        c.capacity_screened_cost_inr,
        2
    ) AS potential_annual_savings_inr,

    ROUND(
        100.0 *
        (
            e.capacity_screened_cost_inr -
            c.capacity_screened_cost_inr
        ) /
        NULLIF(e.capacity_screened_cost_inr, 0),
        2
    ) AS potential_savings_percent,

    CASE
        WHEN c.available_plans = 1
            THEN 'Limited Comparable Options'

        WHEN e.capacity_screened_cost_inr =
             c.capacity_screened_cost_inr
            THEN 'No Cost Difference'

        ELSE 'Evaluate Lower-Cost Alternative'

    END AS optimization_recommendation

FROM ranked c

JOIN ranked e
    ON c.category = e.category
   AND c.team_size = e.team_size

WHERE c.cheapest_rank = 1
  AND e.expensive_rank = 1;


-- =============================================
-- VIEW 07: Data Quality
-- =============================================

CREATE OR REPLACE VIEW vw_data_quality AS

SELECT
    'Data Cleaning' AS validation_type,
    validation_check,
    status

FROM data_quality_report

UNION ALL

SELECT
    'Team Cost Simulation' AS validation_type,
    validation_check,
    status

FROM simulation_quality_report;


-- =============================================
-- VIEW VALIDATION
-- =============================================

SELECT
    table_name AS view_name

FROM information_schema.views

WHERE table_schema = 'public'
  AND table_name LIKE 'vw_%'

ORDER BY table_name;