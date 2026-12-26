-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Database: saas_pricing_analytics
-- Phase: Database Schema Creation
-- Table 1: Software Master

CREATE TABLE software_master (
    software_id VARCHAR(10) PRIMARY KEY,
    software_name VARCHAR(150) NOT NULL,
    category VARCHAR(100) NOT NULL,
    official_website TEXT NOT NULL
);