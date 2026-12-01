# Business Performance & HR Analytics

Employee attrition analysis on the IBM HR Analytics dataset: Python (cleaning, EDA, statistical tests), MySQL (views and queries) and a 3-page dashboard.

## Dashboard

Red bars are above the company average attrition (16.1%, dashed line).

### 1. Workforce Overview
![Workforce Overview](dashboards/01_workforce_overview.png)

### 2. Attrition Drivers
![Attrition Drivers](dashboards/02_attrition_drivers.png)

### 3. Risk Groups and Satisfaction
![Risk Groups and Satisfaction](dashboards/03_risk_groups_satisfaction.png)

> **Note:** the IBM HR dataset is fictional. The results show an analysis method, not a real company.

## Business problem

The company loses 16% of its employees every year. HR wants to know where people leave from, what is linked to leaving, and which groups to look at first.

## Data

IBM HR Analytics Employee Attrition & Performance (Kaggle): 1,470 employees, 35 columns, no missing values, no duplicates.
After cleaning: 29 base columns. Removed: `EmployeeCount`, `Over18`, `StandardHours` (one value only) and `DailyRate`, `HourlyRate`, `MonthlyRate` (correlation with monthly income between -0.02 and 0.04, so they do not reflect pay).
Added: age group, tenure group, income band, promotion group, distance group, and `left_company` (0/1).

## Project structure

```
notebooks/   hr_attrition_analysis.ipynb
sql/         01_create_schema_and_load.sql  02_create_views.sql  03_hr_analysis.sql
data/        hr_clean.csv  attrition_by_group.csv  department_summary.csv  drivers_categorical.csv  drivers_numeric.csv
dashboards/  01_workforce_overview.png  02_attrition_drivers.png  03_risk_groups_satisfaction.png
```

## How to run

1. Download `WA_Fn-UseC_-HR-Employee-Attrition.csv` from Kaggle and put it next to the notebook (or in `/content` on Colab).
2. Run all cells of the notebook. It creates `hr_clean.csv` and the four result files.
3. MySQL 8+: copy `hr_clean.csv` to the `secure_file_priv` folder, change the path in `sql/01_create_schema_and_load.sql`, then run `01`, `02`, and the queries of `03` one by one. The checks in `01` must show 1,470 employees, 237 leavers, 16.12%.
4. Dashboard: see the screenshots in the Dashboard section.

## Key results

| Area | Result |
|---|---|
| Headcount / leavers / attrition | 1,470 / 237 / 16.12% |
| Average monthly income | 6,503 (median 4,919) |
| Employees working overtime | 28.3% |
| Attrition with / without overtime | 30.5% / 10.4% |
| Sales vs R&D | 20.6% vs 13.8% |

## Business insights and recommendations

1. **Overtime is the strongest factor.** 30.5% of employees working overtime left, against 10.4% without it. It has the highest association score (Cramér's V 0.24) and overtime employees leave more at every job satisfaction level (about 2x to 4x).
   *Recommendation:* review overtime workload first, especially for junior roles.
2. **Junior roles lose the most people.** Level 1 employees are 543 of 1,470, but 143 of the 237 leavers (26.3% attrition, against 4.7-14.7% at other levels). Sales Representatives: 39.8%.
   *Recommendation:* build a clear path from Level 1 to Level 2 and review Sales Representative conditions.
3. **The first year is the riskiest.** 34.9% of employees in their first year left; the rate falls to 8.1% after 11 years.
   *Recommendation:* strengthen onboarding and run a check-in at 3, 6 and 12 months.
4. **Pay matters at the bottom.** The lowest income band has 29.3% attrition, against 10.3-14.2% in the other bands. Leavers' median income is 3,202 against 5,204 for stayers.
   *Recommendation:* check salaries in the lowest band against the market.
5. **Single, young and frequently traveling employees leave more.** Single: 25.5% (married 12.5%). Age 18-25: 35.8%. Frequent travel: 24.9% (no travel 8.0%).
   *Recommendation:* offer flexible schedules and review the travel load.
6. **Highest-risk groups.** Overtime + Level 1: 52.6% (156 employees); Overtime + Single: 49.6% (131).
   Adding marital status: overtime + Level 1 + Single reaches 67.8% (40 of 59 left). In the SQL analysis, 20 current employees match the riskiest profile (overtime, job satisfaction 2 or lower, single); most are in R&D.
   *Recommendation:* use these as the first groups for retention interviews (they are leads, see Limitations).
7. **Cost example.** If replacing one employee costs 6 months of salary, the 237 leavers cost about 6.8M, or 5.9% of the annual payroll (114.7M). This is an illustration with an assumed cost.

## Limitations

- Fictional dataset; results do not describe a real company.
- The data is a single snapshot. Associations are not causes (for example, employees may work overtime because colleagues left).
- Highest-risk groups come from many comparisons (minimum 40 employees each), so some may appear by chance. Test them on new data.
- Replacement cost (6 months of salary) is an assumption, not in the data.
- Gender, performance rating and relationship satisfaction showed no significant link to attrition.
- Some groups are small (for example work-life balance score 1: 80 employees; Research Director: 80).

## Tools

Python (pandas, SciPy, matplotlib), MySQL 8, HTML/JavaScript (dashboard).
