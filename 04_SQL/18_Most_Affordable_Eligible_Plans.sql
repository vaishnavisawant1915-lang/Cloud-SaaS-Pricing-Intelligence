-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 08: Most Affordable Eligible Plans

-- Business Question:
-- Which capacity-screened plans offer the lowest
-- estimated annual costs by category and team size?

WITH capacity_screened_plans AS (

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
        capacity_screened_cost_inr

    FROM team_cost_simulation

    WHERE capacity_screened_cost_inr IS NOT NULL
      AND capacity_screened_cost_inr >= 0
),

ranked_plans AS (

    SELECT
        *,

        ROUND(
            capacity_screened_cost_inr /
            NULLIF(team_size, 0),
            2
        ) AS annual_cost_per_user_inr,

        ROUND(
            capacity_screened_cost_inr / 12,
            2
        ) AS monthly_team_cost_inr,

        DENSE_RANK() OVER (
            PARTITION BY category, team_size
            ORDER BY capacity_screened_cost_inr ASC
        ) AS affordability_rank

    FROM capacity_screened_plans
)

SELECT
    category,
    team_size,
    affordability_rank,
    plan_id,
    software_name,
    plan_name,
    pricing_model,
    max_users,
    eligibility_status,

    ROUND(capacity_screened_cost_inr, 2)
        AS annual_team_cost_inr,

    monthly_team_cost_inr,
    annual_cost_per_user_inr

FROM ranked_plans

WHERE affordability_rank <= 3

ORDER BY
    category,
    team_size,
    affordability_rank,
    software_name,
    plan_name;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. The affordability ranking returned 64 records
   across five software categories and five team sizes.

2. Box Business is the lowest-cost capacity-screened
   option in the Cloud Storage category.

3. Microsoft Teams Essentials ranks first in the
   Communication category across all five team sizes.

4. Postman Team ranks first in the Development
   category across all simulated team sizes.

5. Google Workspace Base is the most affordable
   capacity-screened Productivity plan for teams
   of five and ten users.

6. Microsoft 365 Business Basic with Teams ranks
   first in Productivity for teams of 25, 50
   and 100 users.

7. Trello Standard ranks first in Project Management
   across all five team sizes.

BUSINESS IMPLICATION

Organizations can shortlist subscription plans
according to team size, category and estimated
annual subscription expenditure.

Plan selection should consider future team growth
and recorded user capacity restrictions.

LIMITATION

Rankings are based on estimated costs and recorded
user capacity, not complete feature equivalence.

Categories without capacity-screened plans are
excluded from the ranking.

Promotional pricing, minimum seat requirements,
security, storage and licensing conditions require
additional verification.

The cheapest plan is not necessarily the best
business solution.
*/