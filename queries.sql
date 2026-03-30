-- queries.sql — SQL Analytics Lab
-- Module 3: SQL & Relational Data
--
-- Instructions:
--   Write your SQL query beneath each comment block.
--   Do NOT modify the comment markers (-- Q1, -- Q2, etc.) — the autograder uses them.
--   Test each query locally: psql -h localhost -U postgres -d testdb -f queries.sql
--
-- ============================================================

-- Q1: Employee Directory with Departments
-- List all employees with their department name, sorted by department (asc) then salary (desc).
-- Expected columns: first_name, last_name, title, salary, department_name
-- SQL concepts: JOIN, ORDER BY
SELECT
    e.first_name,
    e.last_name,
    e.title,
    e.salary,
    d.name AS department_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
ORDER BY d.name ASC, e.salary DESC;


-- Q2: Department Salary Analysis
-- Total salary expenditure by department. Only departments with total > 150,000.
-- Expected columns: department_name, total_salary
-- SQL concepts: GROUP BY, HAVING, SUM
SELECT
    d.name AS department_name,
    SUM(e.salary) AS total_salary
FROM departments d
JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.name
HAVING SUM(e.salary) > 150000
ORDER BY total_salary DESC;


-- Q3: Highest-Paid Employee per Department
-- For each department, find the employee with the highest salary.
-- Expected columns: department_name, first_name, last_name, salary
-- SQL concepts: Window function (ROW_NUMBER or RANK), CTE
WITH ranked_employees AS (
    SELECT
        d.name AS department_name,
        e.first_name,
        e.last_name,
        e.salary,
        ROW_NUMBER() OVER (
            PARTITION BY e.department_id
            ORDER BY e.salary DESC
        ) AS rn
    FROM employees e
    JOIN departments d
        ON e.department_id = d.department_id
)
SELECT
    department_name,
    first_name,
    last_name,
    salary
FROM ranked_employees
WHERE rn = 1
ORDER BY department_name;


-- Q4: Project Staffing Overview
-- All projects with employee count and total hours. Include projects with 0 assignments.
-- Expected columns: project_name, employee_count, total_hours
-- SQL concepts: LEFT JOIN, GROUP BY, COALESCE
SELECT
    p.name AS project_name,
    COUNT(pa.employee_id) AS employee_count,
    COALESCE(SUM(pa.hours_allocated), 0) AS total_hours
FROM projects p
LEFT JOIN project_assignments pa
    ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name
ORDER BY p.name;


-- Q5: Above-Average Departments
-- Departments where average salary exceeds the company-wide average salary.
-- Expected columns: department_name, avg_salary
-- SQL concepts: CTE
WITH department_averages AS (
    SELECT
        d.name AS department_name,
        AVG(e.salary) AS avg_salary
    FROM departments d
    JOIN employees e
        ON d.department_id = e.department_id
    GROUP BY d.department_id, d.name
),
company_average AS (
    SELECT AVG(salary) AS company_avg_salary
    FROM employees
)
SELECT
    da.department_name,
    ROUND(da.avg_salary, 2) AS avg_salary
FROM department_averages da
CROSS JOIN company_average ca
WHERE da.avg_salary > ca.company_avg_salary
ORDER BY avg_salary DESC;


-- Q6: Running Salary Total
-- Each employee's salary and running total within their department, ordered by hire date.
-- Expected columns: department_name, first_name, last_name, hire_date, salary, running_total
-- SQL concepts: Window function (SUM OVER)
SELECT
    d.name AS department_name,
    e.first_name,
    e.last_name,
    e.hire_date,
    e.salary,
    SUM(e.salary) OVER (
        PARTITION BY e.department_id
        ORDER BY e.hire_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
ORDER BY d.name, e.hire_date;


-- Q7: Unassigned Employees
-- Employees not assigned to any project.
-- Expected columns: first_name, last_name, department_name
-- SQL concepts: LEFT JOIN + NULL check (or NOT EXISTS)
SELECT
    e.first_name,
    e.last_name,
    d.name AS department_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
LEFT JOIN project_assignments pa
    ON e.employee_id = pa.employee_id
WHERE pa.employee_id IS NULL
ORDER BY e.first_name, e.last_name;


-- Q8: Hiring Trends
-- Month-over-month hire count.
-- Expected columns: hire_year, hire_month, hires
-- SQL concepts: EXTRACT, GROUP BY, ORDER BY
SELECT
    EXTRACT(YEAR FROM hire_date) AS hire_year,
    EXTRACT(MONTH FROM hire_date) AS hire_month,
    COUNT(*) AS hires
FROM employees
GROUP BY
    EXTRACT(YEAR FROM hire_date),
    EXTRACT(MONTH FROM hire_date)
ORDER BY hire_year, hire_month;


-- Q9: Schema Design — Employee Certifications
-- Design and implement a certifications tracking system.
--
-- Tasks:
-- 1. CREATE TABLE certifications (certification_id SERIAL PK, name VARCHAR NOT NULL, issuing_org VARCHAR, level VARCHAR)
-- 2. CREATE TABLE employee_certifications (id SERIAL PK, employee_id FK->employees, certification_id FK->certifications, certification_date DATE NOT NULL)
-- 3. INSERT at least 3 certifications and 5 employee_certification records
-- 4. Write a query listing employees with their certifications (JOIN across 3 tables)
--    Expected columns: first_name, last_name, certification_name, issuing_org, certification_date

DROP TABLE IF EXISTS employee_certifications CASCADE;
DROP TABLE IF EXISTS certifications CASCADE;

CREATE TABLE certifications (
    certification_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    issuing_org VARCHAR(255),
    level VARCHAR(50)
);

CREATE TABLE employee_certifications (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    certification_id INTEGER NOT NULL REFERENCES certifications(certification_id),
    certification_date DATE NOT NULL
);

INSERT INTO certifications (name, issuing_org, level) VALUES
('AWS Cloud Practitioner', 'Amazon', 'Beginner'),
('Google Data Analytics', 'Google', 'Intermediate'),
('PMP', 'PMI', 'Advanced');

INSERT INTO employee_certifications (employee_id, certification_id, certification_date) VALUES
(1, 1, '2024-01-15'),
(2, 2, '2024-02-20'),
(3, 3, '2024-03-10'),
(4, 1, '2024-04-05'),
(5, 2, '2024-05-12');

SELECT
    e.first_name,
    e.last_name,
    c.name AS certification_name,
    c.issuing_org,
    ec.certification_date
FROM employee_certifications ec
JOIN employees e
    ON ec.employee_id = e.employee_id
JOIN certifications c
    ON ec.certification_id = c.certification_id
ORDER BY e.first_name, e.last_name, ec.certification_date;


-- ============================================================
-- Stretch / Challenge Extensions
-- ============================================================

-- Tier 1 — At-risk projects
SELECT
    p.name AS project_name,
    p.budget,
    COALESCE(SUM(pa.hours_allocated), 0) AS total_allocated_hours,
    ROUND((COALESCE(SUM(pa.hours_allocated), 0) / p.budget) * 100, 2) AS allocation_pct
FROM projects p
LEFT JOIN project_assignments pa
    ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name, p.budget
HAVING COALESCE(SUM(pa.hours_allocated), 0) > 0.8 * p.budget
ORDER BY allocation_pct DESC;



-- Tier 2 — Department summary view
CREATE OR REPLACE VIEW department_summary_view AS
SELECT
    d.department_id,
    d.name AS department_name,
    COUNT(e.employee_id) AS employee_count,
    COALESCE(SUM(e.salary), 0) AS total_salary,
    ROUND(COALESCE(AVG(e.salary), 0), 2) AS avg_salary
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.name;

-- Tier 2 — Project status view
CREATE OR REPLACE VIEW project_status_view AS
SELECT
    p.project_id,
    p.name AS project_name,
    COUNT(pa.employee_id) AS employee_count,
    COALESCE(SUM(pa.hours_allocated), 0) AS total_hours,
    p.budget
FROM projects p
LEFT JOIN project_assignments pa
    ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name, p.budget;


-- Tier 2 — Department stats function returning JSON
CREATE OR REPLACE FUNCTION get_department_stats(dept_name_input TEXT)
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'department_name', d.name,
        'employee_count', COUNT(DISTINCT e.employee_id),
        'total_salary', COALESCE(SUM(e.salary), 0),
        'active_projects', 0
    )
    INTO result
    FROM departments d
    LEFT JOIN employees e
        ON d.department_id = e.department_id
    WHERE d.name = dept_name_input
    GROUP BY d.name;

    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Tier 3 — Salary history table
DROP TABLE IF EXISTS salary_history CASCADE;

CREATE TABLE salary_history (
    salary_history_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    salary NUMERIC(10,2) NOT NULL CHECK (salary > 0),
    effective_date DATE NOT NULL
);

-- Seed historical salary data
INSERT INTO salary_history (employee_id, salary, effective_date) VALUES
(1, 68000.00, '2023-01-01'),
(1, 72000.00, '2024-01-01'),
(1, 78000.00, '2025-01-01'),

(2, 54000.00, '2023-01-01'),
(2, 59000.00, '2024-01-01'),
(2, 63000.00, '2025-01-01'),

(3, 47000.00, '2023-01-01'),
(3, 52000.00, '2024-01-01'),
(3, 56000.00, '2025-01-01'),

(4, 61000.00, '2023-01-01'),
(4, 66000.00, '2024-01-01'),
(4, 71000.00, '2025-01-01'),

(5, 43000.00, '2023-01-01'),
(5, 47000.00, '2024-01-01'),
(5, 51000.00, '2025-01-01');

-- Migration-style insert: current salary snapshot for employees not already in salary_history
INSERT INTO salary_history (employee_id, salary, effective_date)
SELECT
    e.employee_id,
    e.salary,
    CURRENT_DATE
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM salary_history sh
    WHERE sh.employee_id = e.employee_id
);

-- Tier 3 — Salary growth rate by department over time
WITH department_salary_by_date AS (
    SELECT
        d.name AS department_name,
        sh.effective_date,
        AVG(sh.salary) AS avg_salary
    FROM salary_history sh
    JOIN employees e
        ON sh.employee_id = e.employee_id
    JOIN departments d
        ON e.department_id = d.department_id
    GROUP BY d.name, sh.effective_date
),
growth_calc AS (
    SELECT
        department_name,
        effective_date,
        avg_salary,
        LAG(avg_salary) OVER (
            PARTITION BY department_name
            ORDER BY effective_date
        ) AS previous_avg_salary
    FROM department_salary_by_date
)
SELECT
    department_name,
    effective_date,
    ROUND(avg_salary, 2) AS avg_salary,
    ROUND(previous_avg_salary, 2) AS previous_avg_salary,
    ROUND(avg_salary - previous_avg_salary, 2) AS salary_growth,
    ROUND(
        ((avg_salary - previous_avg_salary) / previous_avg_salary) * 100,
        2
    ) AS growth_rate_pct
FROM growth_calc
WHERE previous_avg_salary IS NOT NULL
ORDER BY department_name, effective_date;


-- Tier 3 — Employees due for salary review
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    d.name AS department_name,
    MAX(sh.effective_date) AS last_salary_change
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
JOIN salary_history sh
    ON e.employee_id = sh.employee_id
GROUP BY
    e.employee_id,
    e.first_name,
    e.last_name,
    d.name
HAVING MAX(sh.effective_date) <= CURRENT_DATE - INTERVAL '12 months'
ORDER BY last_salary_change;
