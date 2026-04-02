-- queries.sql — SQL Analytics Lab
-- Module 3: SQL & Relational Data
--
-- Instructions:
--   Write your SQL query beneath each comment block.
--   Do NOT modify the comment markers (-- Q1, -- Q2, etc.) — the autograder uses them.
--   Test each query locally: psql -h localhost -U postgres -d testdb -f queries.sql
--
-- ============================================================


-- Q1 — Employee Directory with Departments
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    d.name AS department_name,
    e.salary
FROM employees e
JOIN departments d 
  ON e.department_id = d.department_id
ORDER BY d.name ASC, e.salary DESC;

-- Q2 — Department Salary Analysis
SELECT d.name AS department_name,
       SUM(e.salary) AS total_salary
FROM departments d
JOIN employees e 
  ON d.department_id = e.department_id
GROUP BY d.name
HAVING SUM(e.salary) > 150000;

-- Q3 — Highest-Paid Employee per Department
SELECT *
FROM (
    SELECT 
        e.first_name || ' ' || e.last_name AS employee_name,
        d.name AS department_name,
        e.salary,
        ROW_NUMBER() OVER (
            PARTITION BY e.department_id 
            ORDER BY e.salary DESC
        ) AS rnk
    FROM employees e
    JOIN departments d 
      ON e.department_id = d.department_id
) sub
WHERE rnk = 1;

-- Q4 — Project Staffing Overview
SELECT p.name AS project_name,
       COUNT(pa.employee_id) AS total_employees,
       COALESCE(SUM(pa.hours_allocated), 0) AS total_hours
FROM projects p
LEFT JOIN project_assignments pa 
  ON p.project_id = pa.project_id
GROUP BY p.name;

-- Q5 — Above-Average Departments
WITH company_avg AS (
    SELECT AVG(salary) AS avg_salary
    FROM employees
),
dept_avg AS (
    SELECT d.name AS department_name,
           AVG(e.salary) AS dept_avg_salary
    FROM departments d
    JOIN employees e 
      ON d.department_id = e.department_id
    GROUP BY d.name
)
SELECT da.department_name,
       da.dept_avg_salary,
       ca.avg_salary AS company_avg_salary
FROM dept_avg da
CROSS JOIN company_avg ca
WHERE da.dept_avg_salary > ca.avg_salary;

-- Q6 — Running Salary Total
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    d.name AS department_name,
    e.salary,
    SUM(e.salary) OVER (
        PARTITION BY e.department_id
        ORDER BY e.hire_date
    ) AS running_total
FROM employees e
JOIN departments d 
  ON e.department_id = d.department_id;

-- Q7 — Unassigned Employees
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name
FROM employees e
LEFT JOIN project_assignments pa 
  ON e.employee_id = pa.employee_id
WHERE pa.employee_id IS NULL;

-- Q8 — Hiring Trends
WITH hires_per_month AS (
    SELECT 
        EXTRACT(YEAR FROM hire_date) AS year,
        EXTRACT(MONTH FROM hire_date) AS month,
        COUNT(*) AS hires
    FROM employees
    GROUP BY year, month
)
SELECT *
FROM hires_per_month
ORDER BY year, month;

-- Q9 — Employee Certifications
-- 1) Create table for employee certifications (if not exists)
CREATE TABLE IF NOT EXISTS employee_certifications (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employees(employee_id),
    certification_id INTEGER REFERENCES certifications(certification_id),
    certification_date DATE NOT NULL
);

-- 2) Insert sample data
INSERT INTO employee_certifications (employee_id, certification_id, certification_date) VALUES
(1, 1, '2024-01-11'),
(2, 2, '2024-02-12'),
(3, 2, '2024-03-13'),
(1, 3, '2024-04-14'),
(4, 1, '2024-05-15');

-- 3) Query employees with certifications
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    c.name AS certification_name,
    c.issuing_org,
    ec.certification_date
FROM employees e
JOIN employee_certifications ec 
  ON e.employee_id = ec.employee_id
JOIN certifications c 
  ON ec.certification_id = c.certification_id;