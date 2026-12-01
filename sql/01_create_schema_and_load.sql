-- =====================================================================
-- 01_create_schema_and_load.sql
-- Business Performance & HR Analytics: create the database, load hr_clean.csv, run row checks.
-- Needs MySQL 8+.
--
-- BEFORE YOU RUN: copy hr_clean.csv into the secure_file_priv folder
-- (SHOW VARIABLES LIKE 'secure_file_priv';). The path below is already set to
-- C:/ProgramData/MySQL/MySQL Server 26.10/Uploads/ - change it if your folder is different.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS hr_analytics_db CHARACTER SET utf8mb4;
USE hr_analytics_db;

DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
    employee_number            INT PRIMARY KEY,
    age                        INT,
    age_group                  VARCHAR(10),
    gender                     VARCHAR(10),
    marital_status             VARCHAR(15),
    education                  TINYINT,
    education_label            VARCHAR(20),
    education_field            VARCHAR(30),
    department                 VARCHAR(40),
    job_role                   VARCHAR(40),
    job_level                  TINYINT,
    business_travel            VARCHAR(30),
    distance_from_home         INT,
    distance_group             VARCHAR(10),
    over_time                  VARCHAR(3),
    monthly_income             INT,
    annual_income              INT,
    income_band                VARCHAR(20),
    percent_salary_hike        INT,
    performance_rating         TINYINT,
    stock_option_level         TINYINT,
    total_working_years        INT,
    training_times_last_year   INT,
    years_at_company           INT,
    tenure_group               VARCHAR(15),
    years_in_current_role      INT,
    years_since_last_promotion INT,
    promo_group                VARCHAR(25),
    years_with_curr_manager    INT,
    num_companies_worked       INT,
    environment_satisfaction   TINYINT,
    job_involvement            TINYINT,
    job_satisfaction           TINYINT,
    relationship_satisfaction  TINYINT,
    work_life_balance          TINYINT,
    attrition                  VARCHAR(3),
    left_company               TINYINT,
    INDEX idx_department (department),
    INDEX idx_job_role (job_role),
    INDEX idx_left (left_company)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 26.10/Uploads/hr_clean.csv'
INTO TABLE employees
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Checks: compare these values with the KPIs printed by the notebook
SELECT COUNT(*)                                        AS headcount,
       SUM(left_company)                               AS leavers,
       ROUND(SUM(left_company) * 100.0 / COUNT(*), 2)  AS attrition_rate_pct,
       ROUND(AVG(monthly_income), 0)                   AS avg_monthly_income,
       SUM(annual_income)                              AS annual_payroll,
       COUNT(DISTINCT department)                      AS departments,
       COUNT(DISTINCT job_role)                        AS job_roles
FROM employees;

-- Rows with a missing group label (must be 0)
SELECT COUNT(*) AS rows_with_missing_group
FROM employees
WHERE age_group = '' OR tenure_group = '' OR income_band = '' OR promo_group = '' OR distance_group = '';
