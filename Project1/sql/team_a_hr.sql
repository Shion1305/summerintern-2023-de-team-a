USE WAREHOUSE team_a_wh;
USE DATABASE team_a_db;
USE SCHEMA hr;

-- 従業員マスターテーブル（EmployeeMaster）
CREATE or REPLACE TABLE EmployeeMaster (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    position VARCHAR(255) NOT NULL,
    shop_id INT,
    hire_date DATE NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255)
);

CREATE TASK "EmployeeMaster" 
    WAREHOUSE = team_a_wh 
    SCHEDULE = 'USING CRON 30 6 * * * Asia/Tokyo' 
AS
    INSERT INTO
        EmployeeMaster (
            employee_id,
            first_name,
            last_name,
            position,
            shop_id,
            hire_date,
            phone,
            email
        )
    SELECT
        EMPLOYEE_ID,
        FIRST_NAME,
        LAST_NAME,
        POSITION,
        SHOP_ID,
        HIRE_DATE,
        PHONE,
        EMAIL
    FROM airbyte.employeemaster;
ALTER TASK "EmployeeMaster" RESUME;

-- 給与管理テーブル（SalaryTable）
CREATE or REPLACE TABLE SalaryTable (
        salary_id INT PRIMARY KEY,
        employee_id INT NOT NULL,
        base_salary DECIMAL(10, 2) NOT NULL,
        bonus DECIMAL(10, 2) NOT NULL DEFAULT 0,
        deductions DECIMAL(10, 2) NOT NULL DEFAULT 0,
        total_pay DECIMAL(10, 2) NOT NULL,
        payment_date DATE NOT NULL,
        payment_month VARCHAR(7) NOT NULL,
        remarks TEXT
    );

CREATE TASK "SalaryTable" 
    WAREHOUSE = team_a_wh 
    SCHEDULE = 'USING CRON 30 6 * * * Asia/Tokyo' 
AS
    INSERT INTO
        SalaryTable (
            salary_id,
            employee_id,
            base_salary,
            bonus,
            deductions,
            total_pay,
            payment_date,
            payment_month,
            remarks
        )
    SELECT
        salary_id,
        employee_id,
        base_salary,
        bonus,
        deductions,
        total_pay,
        CAST(SUBSTR(payment_date, 1, 10) AS DATE) AS payment_date,
        SUBSTR(payment_date, 1, 7) AS payment_month,
        remarks
    FROM airbyte.salarytable;
ALTER TASK "SalaryTable" RESUME;
