-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Database: saas_pricing_analytics
-- Phase: Database Schema Creation
-- Table 3: Team Cost Simulation

CREATE TABLE team_cost_simulation (

    plan_id VARCHAR(10) NOT NULL,
    software_id VARCHAR(10) NOT NULL,
    software_name VARCHAR(150),
    category VARCHAR(100),
    plan_name VARCHAR(100),
    pricing_model VARCHAR(50),
    annual_cost_annual_billing_inr NUMERIC,
    max_users INTEGER,
    is_unlimited_users BOOLEAN,
    user_limit_status VARCHAR(50),
    team_size INTEGER NOT NULL,
    eligibility_status VARCHAR(50),
    estimated_annual_cost_inr NUMERIC,
    capacity_screened_cost_inr NUMERIC,

    CONSTRAINT pk_team_simulation
        PRIMARY KEY (plan_id, team_size),

    CONSTRAINT fk_simulation_plan
        FOREIGN KEY (plan_id)
        REFERENCES pricing_plans(plan_id),

    CONSTRAINT fk_simulation_software
        FOREIGN KEY (software_id)
        REFERENCES software_master(software_id)
);