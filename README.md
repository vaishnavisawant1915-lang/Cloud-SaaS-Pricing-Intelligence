# Cloud & SaaS Pricing Intelligence and Cost Optimization

**Vaishnavi Sawant** · Excel · Python (pandas) · PostgreSQL · Power BI

When does paying annually make sense, and which software plans can support a growing team? I collected vendor prices for **30 products across 8 categories**, compared billing options and simulated annual costs for teams of 5, 10, 25, 50 and 100.

[Business findings](06_Documentation/01_Business_Insights_and_Recommendations.pdf) · [Project report](06_Documentation/02_Cloud_SaaS_Academic_Report.pdf) · [Power BI file](05_PowerBI/01_SaaS_Pricing_Intelligence.pbix) · [Python notebook](03_Python/01_Data_Cleaning.ipynb)

## Executive overview

![Power BI executive overview showing 122 plans, 23 free plans and 310 team scenarios](07_Images/01_Executive_Overview.png)

The catalogue contains 122 plans. The two analyses use different subsets because each question requires different pricing information.

| Question | Records used | Finding |
| --- | --- | --- |
| Does annual billing cost less for the same plan? | 14 plans with comparable positive rates | 13 cost less annually and one tied. The median discount was 16.7%. |
| Which plans fit each team size? | 62 user-based plans with annual prices × 5 team sizes | 91 scenarios met recorded limits, 44 exceeded them and 175 needed verification. |
| Which tiers deserve a closer review? | Eligible plans grouped by category and team size | At 25 users, Cloud Storage had the widest annual price gap at ₹8,22,000. |

## Pricing and cost optimization

![Power BI dashboard comparing billing discounts, annual team costs and price gaps by category](07_Images/02_Pricing_and_Cost_Optimization.png)

### Which renewal should a buyer review first?

Grammarly Plus had the largest percentage discount (60.8%). Freshsales Enterprise offered the largest rupee difference (₹11,760 per seat per year). For a renewal decision, multiply the rupee difference by the number of seats expected to stay active for the year.

Contract duration matters too. At ₹1,000 per month, four months of Grammarly Plus cost ₹4,000. The annual price of ₹4,704 becomes cheaper in month five.

### What changes for a 25-person team?

Select **25** in the Team Size Filter. The shortlist falls to 18 qualifying plans and the mean annual cost is ₹4,43,678. The billing comparison still covers 14 plans because it measures individual seat prices.

| Box tier | Annual list price for 25 users |
| --- | ---: |
| Business | ₹3,48,000 |
| Enterprise Plus | ₹11,70,000 |
| **Price gap** | **₹8,22,000** |

Check upload limits, external collaboration, security controls and support before switching. At 100 users, the same gap reaches ₹32,88,000. These are alternative scenarios. Actual savings depend on the existing contract, required features and switching costs.

## Reproduce the analysis

1. **Prepare the data.** Open [01_Data_Cleaning.ipynb](03_Python/01_Data_Cleaning.ipynb) in Google Colab. Run the cells in order and upload both Excel workbooks from [01_Dataset](01_Dataset) when prompted. The five exported CSVs are also available in [02_Cleaned_Data](02_Cleaned_Data).
2. **Load PostgreSQL.** Create an empty database named `saas_pricing_analytics`. Run scripts 01–05 from [04_SQL](04_SQL) in order. Import the CSVs below with headers enabled, loading products before plans and plans before scenarios.
3. **Validate and analyze.** Run scripts 06–10 for validation, then 11–19 for business analysis. Start with [billing savings](04_SQL/15_Monthly_vs_Annual_Billing_Savings.sql), [team costs](04_SQL/17_Team_Size_Cost_Analysis.sql) and [tier comparisons](04_SQL/19_Cost_Optimization_Recommendations.sql).
4. **Refresh the dashboard.** Run [script 20](04_SQL/20_Create_Dashboard_Views.sql) to create the views and [script 21](04_SQL/21_Validate_Dashboard_Views.sql) to check row counts. Open the report in Power BI Desktop. To refresh it, point the PostgreSQL connection to your database and sign in locally.

| CSV | PostgreSQL table | Expected rows |
| --- | --- | ---: |
| software_master_cleaned.csv | software_master | 30 |
| pricing_plans_cleaned.csv | pricing_plans | 122 |
| team_cost_simulation.csv | team_cost_simulation | 310 |
| data_quality_report.csv | data_quality_report | 13 |
| simulation_quality_report.csv | simulation_quality_report | 7 |

### Validation check

Count only scenarios with a recorded capacity-screened cost.

```sql
SELECT team_size, COUNT(capacity_screened_cost_inr) AS screened_plans
FROM team_cost_simulation
GROUP BY team_size
ORDER BY team_size;
```

Expected counts are **19, 19, 18, 18 and 17** in ascending team-size order. The 20 exported quality checks passed. Unknown capacity still requires vendor confirmation.

## Sources and assumptions

- Vendor pricing pages were recorded on 20–21 December 2026. The [pricing workbook](01_Dataset/pricing_plans.csv.xlsx) includes the source URLs. Verify current terms before buying.
- USD prices use a fixed rate of ₹90 per dollar. Taxes, negotiated rates and migration expenses may change the result.
- The dashboard’s affordable-plan count applies a capacity rule without a budget ceiling. Each team cost is a simulated estimate.
- [Documentation](06_Documentation) contains the business recommendations and project report. [Dashboard images](07_Images) show both pages with filters cleared.
