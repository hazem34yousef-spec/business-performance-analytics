-- =====================================================================
-- 02_create_views.sql
-- Views used by the analysis and the dashboard.
-- =====================================================================
USE hr_analytics_db;

-- One row with the company KPIs
CREATE OR REPLACE VIEW vw_kpis AS
SELECT COUNT(*)                                        AS headcount,
       SUM(left_company)                               AS leavers,
       ROUND(SUM(left_company) * 100.0 / COUNT(*), 2)  AS attrition_rate_pct,
       ROUND(AVG(age), 1)                              AS avg_age,
       ROUND(AVG(years_at_company), 1)                 AS avg_tenure_years,
       ROUND(AVG(monthly_income), 0)                   AS avg_monthly_income,
       SUM(annual_income)                              AS annual_payroll,
       ROUND(SUM(CASE WHEN over_time = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS overtime_pct,
       ROUND(AVG(job_satisfaction), 2)                 AS avg_job_satisfaction
FROM employees;

-- Department comparison
CREATE OR REPLACE VIEW vw_department_summary AS
SELECT department,
       COUNT(*)                                        AS employees,
       SUM(left_company)                               AS leavers,
       ROUND(SUM(left_company) * 100.0 / COUNT(*), 2)  AS attrition_rate_pct,
       ROUND(AVG(monthly_income), 0)                   AS avg_monthly_income,
       ROUND(AVG(years_at_company), 1)                 AS avg_tenure_years,
       ROUND(AVG(job_satisfaction), 2)                 AS avg_job_satisfaction,
       ROUND(AVG(work_life_balance), 2)                AS avg_work_life_balance,
       ROUND(AVG(performance_rating), 2)               AS avg_performance_rating,
       ROUND(SUM(CASE WHEN over_time = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS overtime_pct
FROM employees
GROUP BY department;

-- Attrition rate for every group of every dimension, in one long table
CREATE OR REPLACE VIEW vw_attrition_by_group AS
SELECT 'department' AS dimension, department AS group_value, COUNT(*) AS employees, SUM(left_company) AS leavers, ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) AS attrition_rate_pct FROM employees GROUP BY department
UNION ALL SELECT 'job_role', job_role, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY job_role
UNION ALL SELECT 'job_level', CAST(job_level AS CHAR), COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY job_level
UNION ALL SELECT 'over_time', over_time, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY over_time
UNION ALL SELECT 'marital_status', marital_status, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY marital_status
UNION ALL SELECT 'business_travel', business_travel, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY business_travel
UNION ALL SELECT 'gender', gender, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY gender
UNION ALL SELECT 'education_field', education_field, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY education_field
UNION ALL SELECT 'age_group', age_group, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY age_group
UNION ALL SELECT 'tenure_group', tenure_group, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY tenure_group
UNION ALL SELECT 'income_band', income_band, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY income_band
UNION ALL SELECT 'promo_group', promo_group, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY promo_group
UNION ALL SELECT 'distance_group', distance_group, COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY distance_group
UNION ALL SELECT 'job_satisfaction', CAST(job_satisfaction AS CHAR), COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY job_satisfaction
UNION ALL SELECT 'work_life_balance', CAST(work_life_balance AS CHAR), COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY work_life_balance
UNION ALL SELECT 'environment_satisfaction', CAST(environment_satisfaction AS CHAR), COUNT(*), SUM(left_company), ROUND(SUM(left_company) * 100.0 / COUNT(*), 2) FROM employees GROUP BY environment_satisfaction;
