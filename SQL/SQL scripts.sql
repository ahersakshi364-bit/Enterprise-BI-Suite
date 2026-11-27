
USE enterprise_bi;
DESCRIBE hr_attrition_raw;



SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT EmployeeNumber) AS Unique_Employees,
    COUNT(DISTINCT Department) AS Departments,
    SUM(Attrition = 'Yes') AS Attrition_Count,
    SUM(Attrition = 'No') AS Active_Count
FROM hr_attrition_raw;

SHOW TABLES;


USE enterprise_bi;

CREATE TABLE IF NOT EXISTS dim_employee (
    EmployeeKey INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeNumber INT NOT NULL UNIQUE,
    Age INT,
    Gender VARCHAR(20),
    MaritalStatus VARCHAR(30),
    Education INT,
    EducationField VARCHAR(100),
    DistanceFromHome INT
);



CREATE TABLE IF NOT EXISTS dim_job (
    JobKey INT AUTO_INCREMENT PRIMARY KEY,
    JobRole VARCHAR(100) NOT NULL,
    JobLevel INT NOT NULL,
    UNIQUE KEY uq_job_role_level (JobRole, JobLevel)
);




CREATE TABLE IF NOT EXISTS dim_department (
    DepartmentKey INT AUTO_INCREMENT PRIMARY KEY,
    Department VARCHAR(100) NOT NULL UNIQUE
);



CREATE TABLE IF NOT EXISTS dim_travel (
    TravelKey INT AUTO_INCREMENT PRIMARY KEY,
    BusinessTravel VARCHAR(100) NOT NULL UNIQUE
);



CREATE TABLE IF NOT EXISTS fact_hr_attrition (
    FactKey INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeNumber INT NOT NULL UNIQUE,
    EmployeeKey INT NOT NULL,
    JobKey INT NOT NULL,
    DepartmentKey INT NOT NULL,
    TravelKey INT NOT NULL,

    Attrition VARCHAR(10),
    OverTime VARCHAR(10),

    MonthlyIncome DECIMAL(12,2),
    DailyRate DECIMAL(12,2),
    HourlyRate DECIMAL(12,2),
    MonthlyRate DECIMAL(12,2),
    PercentSalaryHike INT,

    TotalWorkingYears INT,
    NumCompaniesWorked INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    StockOptionLevel INT,
    StandardHours INT,

    CONSTRAINT fk_fact_employee
        FOREIGN KEY (EmployeeKey)
        REFERENCES dim_employee(EmployeeKey),

    CONSTRAINT fk_fact_job
        FOREIGN KEY (JobKey)
        REFERENCES dim_job(JobKey),

    CONSTRAINT fk_fact_department
        FOREIGN KEY (DepartmentKey)
        REFERENCES dim_department(DepartmentKey),

    CONSTRAINT fk_fact_travel
        FOREIGN KEY (TravelKey)
        REFERENCES dim_travel(TravelKey)
);


USE enterprise_bi;
SHOW TABLES;

DESCRIBE fact_hr_attrition;


USE enterprise_bi;

SELECT
    EmployeeNumber,
    Age,
    Gender,
    MaritalStatus,
    Education,
    EducationField,
    DistanceFromHome,
    JobRole,
    JobLevel,
    Department,
    BusinessTravel,
    Attrition,
    OverTime,
    MonthlyIncome,
    DailyRate,
    HourlyRate,
    MonthlyRate,
    PercentSalaryHike,
    TotalWorkingYears,
    NumCompaniesWorked,
    YearsAtCompany,
    YearsInCurrentRole,
    YearsSinceLastPromotion,
    YearsWithCurrManager,
    StockOptionLevel,
    StandardHours
FROM hr_attrition_raw
LIMIT 5;


USE enterprise_bi;


USE enterprise_bi;

DROP PROCEDURE IF EXISTS sp_load_hr_warehouse;

DELIMITER $$

CREATE PROCEDURE sp_load_hr_warehouse()
BEGIN

    DECLARE v_start_time DATETIME;
    DECLARE v_records_processed INT DEFAULT 0;
    DECLARE v_error_message TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_error_message = MESSAGE_TEXT;

        ROLLBACK;

        INSERT INTO etl_execution_log
        (
            process_name,
            start_time,
            end_time,
            status,
            records_processed,
            error_message
        )
        VALUES
        (
            'HR_WAREHOUSE_LOAD',
            v_start_time,
            NOW(),
            'FAILED',
            0,
            v_error_message
        );
    END;

    SET v_start_time = NOW();

    START TRANSACTION;

    -- 1. Clear existing warehouse records
    DELETE FROM fact_hr_attrition;
    DELETE FROM dim_employee;
    DELETE FROM dim_job;
    DELETE FROM dim_department;
    DELETE FROM dim_travel;

    -- 2. Load employee dimension
    INSERT INTO dim_employee
    (
        EmployeeNumber,
        Age,
        Gender,
        MaritalStatus,
        Education,
        EducationField,
        DistanceFromHome
    )
    SELECT DISTINCT
        EmployeeNumber,
        Age,
        Gender,
        MaritalStatus,
        Education,
        EducationField,
        DistanceFromHome
    FROM hr_attrition_raw;

    -- 3. Load job dimension
    INSERT INTO dim_job
    (
        JobRole,
        JobLevel
    )
    SELECT DISTINCT
        JobRole,
        JobLevel
    FROM hr_attrition_raw;

    -- 4. Load department dimension
    INSERT INTO dim_department
    (
        Department
    )
    SELECT DISTINCT
        Department
    FROM hr_attrition_raw;

    -- 5. Load travel dimension
    INSERT INTO dim_travel
    (
        BusinessTravel
    )
    SELECT DISTINCT
        BusinessTravel
    FROM hr_attrition_raw;

    -- 6. Load central fact table
    INSERT INTO fact_hr_attrition
    (
        EmployeeNumber,
        EmployeeKey,
        JobKey,
        DepartmentKey,
        TravelKey,
        Attrition,
        OverTime,
        MonthlyIncome,
        DailyRate,
        HourlyRate,
        MonthlyRate,
        PercentSalaryHike,
        TotalWorkingYears,
        NumCompaniesWorked,
        YearsAtCompany,
        YearsInCurrentRole,
        YearsSinceLastPromotion,
        YearsWithCurrManager,
        StockOptionLevel,
        StandardHours
    )
    SELECT
        r.EmployeeNumber,
        e.EmployeeKey,
        j.JobKey,
        d.DepartmentKey,
        t.TravelKey,
        r.Attrition,
        r.OverTime,
        r.MonthlyIncome,
        r.DailyRate,
        r.HourlyRate,
        r.MonthlyRate,
        r.PercentSalaryHike,
        r.TotalWorkingYears,
        r.NumCompaniesWorked,
        r.YearsAtCompany,
        r.YearsInCurrentRole,
        r.YearsSinceLastPromotion,
        r.YearsWithCurrManager,
        r.StockOptionLevel,
        r.StandardHours
    FROM hr_attrition_raw r
    INNER JOIN dim_employee e
        ON r.EmployeeNumber = e.EmployeeNumber
    INNER JOIN dim_job j
        ON r.JobRole = j.JobRole
       AND r.JobLevel = j.JobLevel
    INNER JOIN dim_department d
        ON r.Department = d.Department
    INNER JOIN dim_travel t
        ON r.BusinessTravel = t.BusinessTravel;

    SET v_records_processed = ROW_COUNT();

    COMMIT;

    -- 7. Record successful execution
    INSERT INTO etl_execution_log
    (
        process_name,
        start_time,
        end_time,
        status,
        records_processed,
        error_message
    )
    VALUES
    (
        'HR_WAREHOUSE_LOAD',
        v_start_time,
        NOW(),
        'SUCCESS',
        v_records_processed,
        NULL
    );

END$$

DELIMITER ;



SHOW PROCEDURE STATUS
WHERE Db = 'enterprise_bi';

SHOW CREATE PROCEDURE sp_load_hr_warehouse;



USE enterprise_bi;

DROP PROCEDURE IF EXISTS sp_load_hr_warehouse;

DELIMITER $$

CREATE PROCEDURE sp_load_hr_warehouse()
BEGIN

    DECLARE v_start_time DATETIME;
    DECLARE v_records_processed INT DEFAULT 0;
    DECLARE v_error_message TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_error_message = MESSAGE_TEXT;

        ROLLBACK;

        INSERT INTO etl_execution_log
        (
            process_name,
            start_time,
            end_time,
            status,
            records_processed,
            error_message
        )
        VALUES
        (
            'HR_WAREHOUSE_LOAD',
            v_start_time,
            NOW(),
            'FAILED',
            0,
            v_error_message
        );
    END;

    SET v_start_time = NOW();

    START TRANSACTION;

    DELETE FROM fact_hr_attrition;
    DELETE FROM dim_employee;
    DELETE FROM dim_job;
    DELETE FROM dim_department;
    DELETE FROM dim_travel;

    INSERT INTO dim_employee
    (
        EmployeeNumber,
        Age,
        Gender,
        MaritalStatus,
        Education,
        EducationField,
        DistanceFromHome
    )
    SELECT DISTINCT
        EmployeeNumber,
        Age,
        Gender,
        MaritalStatus,
        Education,
        EducationField,
        DistanceFromHome
    FROM hr_attrition_raw;

    INSERT INTO dim_job
    (
        JobRole,
        JobLevel
    )
    SELECT DISTINCT
        JobRole,
        JobLevel
    FROM hr_attrition_raw;

    INSERT INTO dim_department
    (
        Department
    )
    SELECT DISTINCT
        Department
    FROM hr_attrition_raw;

    INSERT INTO dim_travel
    (
        BusinessTravel
    )
    SELECT DISTINCT
        BusinessTravel
    FROM hr_attrition_raw;

    INSERT INTO fact_hr_attrition
    (
        EmployeeNumber,
        EmployeeKey,
        JobKey,
        DepartmentKey,
        TravelKey,
        Attrition,
        OverTime,
        MonthlyIncome,
        DailyRate,
        HourlyRate,
        MonthlyRate,
        PercentSalaryHike,
        TotalWorkingYears,
        NumCompaniesWorked,
        YearsAtCompany,
        YearsInCurrentRole,
        YearsSinceLastPromotion,
        YearsWithCurrManager,
        StockOptionLevel,
        StandardHours
    )
    SELECT
        r.EmployeeNumber,
        e.EmployeeKey,
        j.JobKey,
        d.DepartmentKey,
        t.TravelKey,
        r.Attrition,
        r.OverTime,
        r.MonthlyIncome,
        r.DailyRate,
        r.HourlyRate,
        r.MonthlyRate,
        r.PercentSalaryHike,
        r.TotalWorkingYears,
        r.NumCompaniesWorked,
        r.YearsAtCompany,
        r.YearsInCurrentRole,
        r.YearsSinceLastPromotion,
        r.YearsWithCurrManager,
        r.StockOptionLevel,
        r.StandardHours
    FROM hr_attrition_raw r
    INNER JOIN dim_employee e
        ON r.EmployeeNumber = e.EmployeeNumber
    INNER JOIN dim_job j
        ON r.JobRole = j.JobRole
       AND r.JobLevel = j.JobLevel
    INNER JOIN dim_department d
        ON r.Department = d.Department
    INNER JOIN dim_travel t
        ON r.BusinessTravel = t.BusinessTravel;

    SET v_records_processed = ROW_COUNT();

    COMMIT;

    INSERT INTO etl_execution_log
    (
        process_name,
        start_time,
        end_time,
        status,
        records_processed,
        error_message
    )
    VALUES
    (
        'HR_WAREHOUSE_LOAD',
        v_start_time,
        NOW(),
        'SUCCESS',
        v_records_processed,
        NULL
    );

END$$

DELIMITER ;



SHOW PROCEDURE STATUS
WHERE Db = 'enterprise_bi'
AND Name = 'sp_load_hr_warehouse';



USE enterprise_bi;
CALL sp_load_hr_warehouse();


USE enterprise_bi;
SELECT COUNT(*) AS employee_dimension_rows
FROM dim_employee;
SELECT COUNT(*) AS job_dimension_rows
FROM dim_job;
SELECT COUNT(*) AS department_dimension_rows
FROM dim_department;
SELECT COUNT(*) AS travel_dimension_rows
FROM dim_travel;
SELECT COUNT(*) AS fact_table_rows
FROM fact_hr_attrition;


SELECT *
FROM etl_execution_log
ORDER BY log_id DESC
LIMIT 5;


USE enterprise_bi;
SELECT 'dim_employee' AS table_name, COUNT(*) AS total_rows
FROM dim_employee
UNION ALL
SELECT 'dim_job', COUNT(*)
FROM dim_job
UNION ALL
SELECT 'dim_department', COUNT(*)
FROM dim_department
UNION ALL
SELECT 'dim_travel', COUNT(*)
FROM dim_travel
UNION ALL
SELECT 'fact_hr_attrition', COUNT(*)
FROM fact_hr_attrition;




USE enterprise_bi;

CREATE EVENT IF NOT EXISTS ev_load_hr_warehouse_daily

ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY

ON COMPLETION PRESERVE
ENABLE

DO
    CALL sp_load_hr_warehouse();



SHOW EVENTS FROM enterprise_bi;


SHOW VARIABLES LIKE 'event_scheduler';

SHOW EVENTS FROM enterprise_bi;

SHOW CREATE EVENT enterprise_bi.ev_load_hr_warehouse_daily;

CALL sp_load_hr_warehouse();

SHOW VARIABLES LIKE 'event_scheduler';

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    INTERVAL_VALUE,
    INTERVAL_FIELD
FROM information_schema.EVENTS
WHERE EVENT_SCHEMA = 'enterprise_bi'
AND EVENT_NAME = 'ev_load_hr_warehouse_daily';