-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 07: Team Size Cost Analysis

-- Business Question:
-- How does estimated annual subscription expenditure
-- change with increasing team size?

WITH team_cost_summary AS (

    SELECT
        team_size,

        COUNT(*) AS total_simulated_plans,

        COUNT(estimated_annual_cost_inr)
            AS plans_with_cost_estimates,

        COUNT(capacity_screened_cost_inr)
            AS capacity_screened_plans,

        AVG(estimated_annual_cost_inr)
            AS avg_estimated_annual_cost,

        MIN(capacity_screened_cost_inr)
            AS min_screened_annual_cost,

        AVG(capacity_screened_cost_inr)
            AS avg_screened_annual_cost,

        MAX(capacity_screened_cost_inr)
            AS max_screened_annual_cost

    FROM team_cost_simulation

    GROUP BY team_size
),

cost_growth AS (

    SELECT
        *,

        LAG(avg_estimated_annual_cost) OVER (
            ORDER BY team_size
        ) AS previous_team_avg_cost

    FROM team_cost_summary
)

SELECT
    team_size,

    total_simulated_plans,

    plans_with_cost_estimates,

    capacity_screened_plans,

    ROUND(
        100.0 * capacity_screened_plans /
        NULLIF(total_simulated_plans, 0),
        2
    ) AS capacity_screened_percent,

    ROUND(avg_estimated_annual_cost, 2)
        AS avg_estimated_annual_cost_inr,

    ROUND(min_screened_annual_cost, 2)
        AS min_screened_annual_cost_inr,

    ROUND(avg_screened_annual_cost, 2)
        AS avg_screened_annual_cost_inr,

    ROUND(max_screened_annual_cost, 2)
        AS max_screened_annual_cost_inr,

    ROUND(
        avg_screened_annual_cost /
        NULLIF(team_size, 0),
        2
    ) AS avg_screened_annual_cost_per_user,

    ROUND(
        100.0 *
        (
            avg_estimated_annual_cost -
            previous_team_avg_cost
        ) /
        NULLIF(previous_team_avg_cost, 0),
        2
    ) AS cost_growth_percent

FROM cost_growth

ORDER BY team_size;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. A total of 310 cost scenarios were evaluated
   across 62 pricing plans and five team sizes.

2. All 310 scenarios have estimated annual
   subscription costs.

3. A total of 91 scenarios have capacity-screened
   annual cost estimates.

4. The average estimated annual subscription cost
   increases from approximately INR 2.16 lakh for
   five users to INR 43.15 lakh for 100 users.

5. Capacity-screened plan availability decreases
   from 30.65% for five users to 27.42% for
   100 users.

6. Estimated subscription costs increase
   proportionally with team size in the
   simulated pricing model.

7. The number of capacity-screened plans decreases
   from 19 to 17 as team size increases.

BUSINESS IMPLICATION

Organizations should consider future team growth
and recorded user limits before selecting
SaaS subscription plans.

Selecting scalable subscription plans can help
organizations manage long-term software expenditure.

LIMITATION

Capacity screening is based on recorded user limits
and does not guarantee complete licensing eligibility.

Estimated costs depend on collected prices,
currency conversion assumptions and pricing models.

Average capacity-screened costs may reflect
different sets of plans across team sizes.

These averages represent individual subscription
alternatives, not the total cost of a software stack.

Taxes, volume discounts and enterprise negotiations
are not included unless captured in the source data.
*/