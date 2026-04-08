# KPI Brief — Levant Tech Solutions

## KPI 1: Departmental Compensation Average

**Definition:** Calculated by taking the AVG(salary) from the `employees` table, grouped by `department_name` (Reference: Q5).
**Current value:** Engineering ($78,166.67), Research ($69,750.00), Finance ($68,833.33), Marketing ($64,666.67).
**Interpretation:** This value identifies the most resource-intensive departments. Engineering is the primary cost center with a total expenditure of $938,000.00.

## KPI 2: Employee-to-Project Ratio

**Definition:** Calculated by counting `employee_id` per `project_id` in the `project_assignments` table (Reference: Q4).
**Current value:** AI Recommendation Engine (8), Data Warehouse Migration (8), Cloud Infrastructure Migration (7).
**Interpretation:** This indicates resource distribution. High investment is seen in AI and Data, while the Blockchain Pilot and Quantum Research currently show a ratio of 0.

## KPI 3: Employee Bench Rate

**Definition:** Count of employees where `project_id` IS NULL in a LEFT JOIN between `employees` and `project_assignments` (Reference: Q7).
**Current value:** 18 Employees (including Sana Zu'bi, Nadia Barakat, and Haneen Rabadi).
**Interpretation:** This represents the number of staff members currently available for new projects. A bench of 18 suggests significant capacity to scale or reassign staff.