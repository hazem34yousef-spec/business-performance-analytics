-- =====================================================================
-- 03_hr_analysis.sql
-- HR analysis queries. Run each query on its own and compare it with the notebook.
-- =====================================================================
USE hr_analytics_db;

-- Q1. Company KPIs
SELECT * FROM vw_kpis;

-- Q2. Department comparison (highest attrition first)
SELECT * FROM vw_department_summary ORDER BY attrition_rate_pct DESC;

-- Q3. Job roles ranked by attrition rate
SELECT group_value AS job_role, employees, leavers, attrition_rate_pct,
       RANK() OVER (ORDER BY attrition_rate_pct DESC) AS risk_rank
FROM vw_attrition_by_group
WHERE dimension = 'job_role'
ORDER BY attrition_rate_pct DESC;

-- Q4. Overtime effect
SELECT group_value AS over_time, employees, leavers, attrition_rate_pct
FROM vw_attrition_by_group
WHERE dimension = 'over_time';

-- Q5. Overtime together with job satisfaction (1 = low, 4 = high)
SELECT job_satisfaction,
       over_time,
       COUNT(*)                                        AS employees,
       ROUND(SUM(left_company) * 100.0 / COUNT(*), 1)  AS attrition_rate_pct
FROM employees
GROUP BY job_satisfaction, over_time
ORDER BY job_satisfaction, over_time;

-- Q6. Attrition by tenure group
SELECT group_value AS tenure_group, employees, leavers, attrition_rate_pct
FROM vw_attrition_by_group
WHERE dimension = 'tenure_group'
ORDER BY CASE group_value WHEN '0-1 years' THEN 1 WHEN '2-3 years' THEN 2 WHEN '4-5 years' THEN 3 WHEN '6-10 years' THEN 4 ELSE 5 END;

-- Q7. Attrition by time since the last promotion
SELECT group_value AS promo_group, employees, leavers, attrition_rate_pct
FROM vw_attrition_by_group
WHERE dimension = 'promo_group'
ORDER BY CASE group_value WHEN 'Promoted this year' THEN 1 WHEN '1-2 years ago' THEN 2 WHEN '3-5 years ago' THEN 3 ELSE 4 END;

-- Q8. Average monthly income of leavers and stayers in the same job level
SELECT job_level,
       COUNT(*)                                                         AS employees,
       ROUND(AVG(CASE WHEN left_company = 1 THEN monthly_income END), 0) AS avg_income_leavers,
       ROUND(AVG(CASE WHEN left_company = 0 THEN monthly_income END), 0) AS avg_income_stayers
FROM employees
GROUP BY job_level
ORDER BY job_level;

-- Q9. Groups with the highest attrition: overtime + job level + marital status (at least 30 employees)
SELECT over_time, job_level, marital_status,
       COUNT(*)                                        AS employees,
       SUM(left_company)                               AS leavers,
       ROUND(SUM(left_company) * 100.0 / COUNT(*), 1)  AS attrition_rate_pct
FROM employees
GROUP BY over_time, job_level, marital_status
HAVING COUNT(*) >= 30
ORDER BY attrition_rate_pct DESC
LIMIT 10;

-- Q10. Cost illustration: what the leavers cost if replacing one employee takes 6 months of salary
-- ASSUMPTION: 6 months. Change the number to test another scenario.
SELECT SUM(left_company)                                          AS leavers,
       SUM(CASE WHEN left_company = 1 THEN annual_income END)     AS annual_payroll_of_leavers,
       SUM(CASE WHEN left_company = 1 THEN monthly_income END) * 6 AS estimated_replacement_cost,
       ROUND(SUM(CASE WHEN left_company = 1 THEN monthly_income END) * 6 * 100.0 / SUM(annual_income), 1) AS pct_of_annual_payroll
FROM employees;

-- Q11. Employees in the riskiest profile (overtime + low job satisfaction + single) who are still here
SELECT department, job_role, COUNT(*) AS employees_at_risk
FROM employees
WHERE left_company = 0
  AND over_time = 'Yes'
  AND job_satisfaction <= 2
  AND marital_status = 'Single'
GROUP BY department, job_role
ORDER BY employees_at_risk DESC;
