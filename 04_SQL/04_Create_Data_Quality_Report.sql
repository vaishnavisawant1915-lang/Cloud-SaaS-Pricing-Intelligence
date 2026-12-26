-- Project: SaaS Pricing Intelligence and Cost Optimization
-- Database: saas_pricing_analytics
-- Phase: Database Schema Creation
-- Table 4: Data Quality Report

CREATE TABLE data_quality_report (

    validation_check VARCHAR(150) PRIMARY KEY,
    status VARCHAR(20) NOT NULL,

    CONSTRAINT chk_validation_status
        CHECK (status IN ('PASSED', 'FAILED'))
);