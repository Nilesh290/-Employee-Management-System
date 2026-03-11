create database Employee;
use Employee;
-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);
show tables;
select * from employee;
select * from jobdepartment;
select * from leaves;
select * from payroll;
select * from qualification;
select * from salarybonus;


-- EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_ID) AS total_employees
FROM Employee;
-- Which departments have the highest number of employees?
SELECT jd.jobdept AS department,
       COUNT(e.emp_ID) AS employee_count
FROM Employee e
JOIN JobDepartment jd ON e.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY employee_count DESC;
-- What is the average salary per department?
SELECT jd.jobdept AS department,
       AVG(sb.amount) AS avg_salary
FROM SalaryBonus sb
JOIN JobDepartment jd ON sb.Job_ID = jd.Job_ID
GROUP BY jd.jobdept;
-- Who are the top 5 highest-paid employees?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    p.total_amount
FROM Payroll p
JOIN Employee e ON p.emp_ID = e.emp_ID
ORDER BY p.total_amount DESC
LIMIT 5;
-- What is the total salary expenditure across the company?
SELECT SUM(total_amount) AS total_company_salary
FROM Payroll;

--  JOB ROLE AND DEPARTMENT ANALYSIS
SELECT jobdept AS department,
       COUNT(DISTINCT name) AS total_job_roles
FROM JobDepartment
GROUP BY jobdept;
-- What is the average salary range per department?
SELECT jd.jobdept AS department,
       AVG(sb.amount) AS avg_salary
FROM JobDepartment jd
JOIN SalaryBonus sb 
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept;
-- Which job roles offer the highest salary?
SELECT jd.name AS job_role,
       MAX(sb.amount) AS highest_salary
FROM JobDepartment jd
JOIN SalaryBonus sb 
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.name
ORDER BY highest_salary DESC;
-- Which departments have the highest total salary allocation?
SELECT jd.jobdept AS department,
       SUM(sb.amount) AS total_salary
FROM JobDepartment jd
JOIN SalaryBonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_salary DESC;

-- QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT Emp_ID) AS Employees_With_Qualification
FROM Qualification;
-- Which positions require the most qualifications?
SELECT Position,
       COUNT(Emp_ID) AS Num_Qualifications
FROM Qualification
GROUP BY Position
ORDER BY Num_Qualifications DESC;
-- Which employees have the highest number of qualifications?
SELECT e.emp_ID,
       e.firstname,
       e.lastname,
       COUNT(q.QualID) AS Num_Qualifications
FROM Qualification q
JOIN Employee e ON q.Emp_ID = e.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY Num_Qualifications DESC
LIMIT 5;

--  LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT YEAR(date) AS Leave_Year,
       COUNT(DISTINCT emp_ID) AS Employees_Took_Leave
FROM Leaves
GROUP BY YEAR(date)
ORDER BY Employees_Took_Leave DESC
LIMIT 1;
-- What is the average number of leave days taken by its employees per department?
SELECT jd.jobdept AS Department,
       AVG(Leave_Count) AS Avg_Leave_Days
FROM (
    SELECT emp_ID, COUNT(*) AS Leave_Count
    FROM Leaves
    GROUP BY emp_ID
) AS emp_leaves
JOIN Employee e ON emp_leaves.emp_ID = e.emp_ID
JOIN JobDepartment jd ON e.Job_ID = jd.Job_ID
GROUP BY jd.jobdept;
-- Which employees have taken the most leaves?
SELECT e.emp_ID,
       e.firstname,
       e.lastname,
       COUNT(l.leave_ID) AS Total_Leaves
FROM Leaves l
JOIN Employee e ON l.emp_ID = e.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY Total_Leaves DESC
LIMIT 5;
-- What is the total number of leave days taken company-wide?
SELECT COUNT(*) AS Total_Leave_Days
FROM Leaves;
-- How do leave days correlate with payroll amounts?
SELECT 
    e.emp_ID,
    e.firstname,
    e.lastname,
    COUNT(l.leave_ID) AS Total_Leaves,
    SUM(p.total_amount) AS Total_Payroll
FROM Employee e
LEFT JOIN Leaves l ON e.emp_ID = l.emp_ID
LEFT JOIN Payroll p ON e.emp_ID = p.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY Total_Leaves DESC;

--  PAYROLL AND COMPENSATION ANALYSIS
SELECT 
    YEAR(date) AS Year,
    MONTH(date) AS Month,
    SUM(total_amount) AS Total_Monthly_Payroll
FROM Payroll
GROUP BY YEAR(date), MONTH(date)
ORDER BY Year, Month;
-- What is the average bonus given per department?
SELECT 
    jd.jobdept AS Department,
    AVG(sb.bonus) AS Avg_Bonus
FROM SalaryBonus sb
JOIN JobDepartment jd 
    ON sb.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY Avg_Bonus DESC;
-- Which department receives the highest total bonuses?
SELECT 
    jd.jobdept AS Department,
    SUM(sb.bonus) AS Total_Bonus
FROM SalaryBonus sb
JOIN JobDepartment jd 
    ON sb.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY Total_Bonus DESC
LIMIT 1;
-- What is the average value of total_amount after considering leave deductions?
SELECT 
    AVG(total_amount) AS Avg_Final_Payroll
FROM Payroll;






