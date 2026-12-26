-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Phase: SQL Business Analysis
-- Analysis 09: Cost Optimization Recommendations

-- Business Question:
-- What is the potential cost difference between
-- the cheapest and most expensive screened plans
-- within each category and team size?

WITH screened_plans AS (

    SELECT
        plan_id,
        software_name,
        category,
        plan_name,
        team_size,
        capacity_screened_cost_inr

    FROM team_cost_simulation

    WHERE capacity_screened_cost_inr IS NOT NULL
      AND capacity_screened_cost_inr >= 0
),

ranked_plans AS (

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

    FROM screened_plans
),

cost_comparison AS (

    SELECT
        c.category,
        c.team_size,
        c.available_plans,

        c.software_name AS lowest_cost_software,
        c.plan_name AS lowest_cost_plan,

        c.capacity_screened_cost_inr
            AS lowest_annual_cost_inr,

        e.software_name AS highest_cost_software,
        e.plan_name AS highest_cost_plan,

        e.capacity_screened_cost_inr
            AS highest_annual_cost_inr

    FROM ranked_plans c

    JOIN ranked_plans e
        ON c.category = e.category
       AND c.team_size = e.team_size

    WHERE c.cheapest_rank = 1
      AND e.expensive_rank = 1
)

SELECT
    category,
    team_size,
    available_plans,

    lowest_cost_software,
    lowest_cost_plan,

    ROUND(lowest_annual_cost_inr, 2)
        AS lowest_annual_cost_inr,

    highest_cost_software,
    highest_cost_plan,

    ROUND(highest_annual_cost_inr, 2)
        AS highest_annual_cost_inr,

    ROUND(
        highest_annual_cost_inr -
        lowest_annual_cost_inr,
        2
    ) AS potential_annual_savings_inr,

    ROUND(
        100.0 *
        (
            highest_annual_cost_inr -
            lowest_annual_cost_inr
        ) /
        NULLIF(highest_annual_cost_inr, 0),
        2
    ) AS potential_savings_percent,

    CASE
        WHEN available_plans = 1
            THEN 'Limited Comparable Options'

        WHEN highest_annual_cost_inr =
             lowest_annual_cost_inr
            THEN 'No Cost Difference'

        ELSE 'Evaluate Lower-Cost Alternative'

    END AS optimization_recommendation

FROM cost_comparison

ORDER BY
    team_size,
    potential_annual_savings_inr DESC,
    category;

/*
KEY FINDINGS AND BUSINESS INSIGHTS

1. A total of 25 category and team-size combinations
   were evaluated for cost optimization.

2. Productivity shows the highest potential percentage
   savings for teams of five and ten users.

3. Microsoft Teams Essentials provides a lower-cost
   alternative to Zoom Business in Communication.

4. Trello Standard provides a lower-cost alternative
   to Asana Advanced in Project Management.

5. Box Business provides a lower-cost alternative
   to Box Enterprise Plus in Cloud Storage.

6. Development has limited comparable options,
   with only Postman Team passing capacity screening.

7. Potential absolute savings increase with team
   size under the simulated pricing assumptions.

BUSINESS IMPLICATION

Organizations can use category-wise cost comparisons
to identify lower-cost subscription alternatives
and estimate potential budget reductions.

LIMITATION

The highest-cost plan is used as a hypothetical
comparison baseline, not actual business expenditure.

Plans may differ in features, security, storage,
support and licensing conditions.

Estimated cost differences do not represent
guaranteed or realized savings.

Promotional prices and renewal conditions must
be verified before making purchase decisions.
*/