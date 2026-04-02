# KPI Brief — Levant Tech Solutions


## KPI 1: Department Salary Efficiency

**Definition:**
The average salary per employee in each department, calculated using AVG(salary) from the employees table joined with departments.

**Current value:**
Engineering: 78,166  
Research: 69,750  
Marketing: 64,666  
Finance: 68,833  

**Interpretation:**
The Engineering department has the highest average salary, indicating more experienced or highly skilled employees in this department.

---

## KPI 2: Project Staffing Ratio

**Definition:**
The number of employees assigned to each project, calculated using COUNT(employee_id) from the project_assignments table.

**Current value:**
AI Recommendation Engine: 8  
Cloud Infrastructure Migration: 7  
Blockchain Pilot: 0  
Quantum Computing Research: 0  

**Interpretation:**
Some projects have no assigned employees, indicating potential gaps in resource allocation or projects that have not yet started.

---

## KPI 3: Employee Utilization Rate

**Definition:**
The percentage of employees assigned to at least one project, calculated by comparing employees in project_assignments with total employees.

**Current value:**
Approximately 75%

**Interpretation:**
Around 25% of employees are not assigned to any project, suggesting an opportunity to improve workforce utilization.