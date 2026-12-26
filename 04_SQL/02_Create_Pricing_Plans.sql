-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Database: saas_pricing_analytics
-- Table 2: Pricing Plans

CREATE TABLE pricing_plans (
    plan_id VARCHAR(10) PRIMARY KEY,
    software_id VARCHAR(10) NOT NULL,
    plan_name VARCHAR(200) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    monthly_price NUMERIC,
    annual_billing_monthly_price NUMERIC,
    pricing_model VARCHAR(100),
    user_limit TEXT,
    storage_limit TEXT,
    api_limit TEXT,
    source_url TEXT,
    collected_date DATE,
    regular_annual_monthly_price NUMERIC,
    displayed_discount_percent NUMERIC,
    message_history TEXT,
    app_integrations TEXT,
    group_meetings TEXT,
    ai_level TEXT,
    workspaces TEXT,
    pricing_notes TEXT,
    exchange_rate_to_inr NUMERIC,
    monthly_price_inr NUMERIC,
    annual_billing_monthly_price_inr NUMERIC,
    regular_annual_monthly_price_inr NUMERIC,
    annual_cost_monthly_billing_inr NUMERIC,
    annual_cost_annual_billing_inr NUMERIC,
    regular_annual_cost_inr NUMERIC,
    annual_savings_inr NUMERIC,
    calculated_discount_percent NUMERIC,
    has_promotional_pricing BOOLEAN,
    promotional_savings_inr NUMERIC,
    promotional_discount_percent NUMERIC,
    pricing_category VARCHAR(50),
    is_unlimited_users BOOLEAN,
    max_users INTEGER,
    user_limit_status VARCHAR(50),

    CONSTRAINT fk_pricing_software
        FOREIGN KEY (software_id)
        REFERENCES software_master(software_id)
);