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
      
    

-- Q2: Department Salary Analysis
-- Total salary expenditure by department. Only departments with total > 150,000.
-- Expected columns: department_name, total_salary
-- SQL concepts: GROUP BY, HAVING, SUM


-- Q3: Highest-Paid Employee per Department
-- For each department, find the employee with the highest salary.
-- Expected columns: department_name, first_name, last_name, salary
-- SQL concepts: Window function (ROW_NUMBER or RANK), CTE


-- Q4: Project Staffing Overview
-- All projects with employee count and total hours. Include projects with 0 assignments.
-- Expected columns: project_name, employee_count, total_hours
-- SQL concepts: LEFT JOIN, GROUP BY, COALESCE


-- Q5: Above-Average Departments
-- Departments where average salary exceeds the company-wide average salary.
-- Expected columns: department_name, avg_salary
-- SQL concepts: CTE


-- Q6: Running Salary Total
-- Each employee's salary and running total within their department, ordered by hire date.
-- Expected columns: department_name, first_name, last_name, hire_date, salary, running_total
-- SQL concepts: Window function (SUM OVER)


-- Q7: Unassigned Employees
-- Employees not assigned to any project.
-- Expected columns: first_name, last_name, department_name
-- SQL concepts: LEFT JOIN + NULL check (or NOT EXISTS)


-- Q8: Hiring Trends
-- Month-over-month hire count.
-- Expected columns: hire_year, hire_month, hires
-- SQL concepts: EXTRACT, GROUP BY, ORDER BY


-- Q9: Schema Design — Employee Certifications
-- Design and implement a certifications tracking system.
--
-- Tasks:
-- 1. CREATE TABLE certifications (certification_id SERIAL PK, name VARCHAR NOT NULL, issuing_org VARCHAR, level VARCHAR)
-- 2. CREATE TABLE employee_certifications (id SERIAL PK, employee_id FK->employees, certification_id FK->certifications, certification_date DATE NOT NULL)
-- 3. INSERT at least 3 certifications and 5 employee_certification records
-- 4. Write a query listing employees with their certifications (JOIN across 3 tables)
--    Expected columns: first_name, last_name, certification_name, issuing_org, certification_date


-- ===================================
-- Levant Tech Solutions — SQL Queries
-- ===================================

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