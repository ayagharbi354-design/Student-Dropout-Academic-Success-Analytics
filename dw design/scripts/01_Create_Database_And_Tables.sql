/* Student_Simple.sql - SQL Server 2025 / SSMS 22 (F5). Re-runnable. */

USE master;
GO
IF DB_ID('Student') IS NOT NULL
BEGIN
    ALTER DATABASE Student SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Student;
END;
GO
CREATE DATABASE Student;
GO
USE Student;
GO

/* 1. STAGING TABLE (raw CSV/Excel, everything VARCHAR) */
CREATE TABLE dbo.Stg_Student
(
    Student_ID VARCHAR(50), Marital_status VARCHAR(50), Application_mode VARCHAR(50),
    Application_order VARCHAR(50), Course VARCHAR(50), Attendance VARCHAR(50),
    Previous_qualification VARCHAR(50), Previous_qualification_grade VARCHAR(50),
    Nationality VARCHAR(50), Mother_qualification VARCHAR(50), Father_qualification VARCHAR(50),
    Mother_occupation VARCHAR(50), Father_occupation VARCHAR(50), Admission_grade VARCHAR(50),
    Displaced VARCHAR(50), Special_needs VARCHAR(50), Debtor VARCHAR(50),
    Tuition_up_to_date VARCHAR(50), Gender VARCHAR(50), Scholarship_holder VARCHAR(50),
    Age_at_enrollment VARCHAR(50), International VARCHAR(50),
    Sem1_credited VARCHAR(50), Sem1_enrolled VARCHAR(50), Sem1_evaluations VARCHAR(50),
    Sem1_approved VARCHAR(50), Sem1_grade VARCHAR(50), Sem1_without_eval VARCHAR(50),
    Sem2_credited VARCHAR(50), Sem2_enrolled VARCHAR(50), Sem2_evaluations VARCHAR(50),
    Sem2_approved VARCHAR(50), Sem2_grade VARCHAR(50), Sem2_without_eval VARCHAR(50),
    Unemployment_rate VARCHAR(50), Inflation_rate VARCHAR(50), GDP VARCHAR(50),
    Target VARCHAR(50), Academic_Year VARCHAR(50), Enrollment_Year VARCHAR(50),
    Graduation_Date VARCHAR(50), Withdrawal_Date VARCHAR(50)
);
GO

/* 2. DIMENSIONS (5, including Dim_Date) */

-- Q1, Q12 : trend / time of the outcome
CREATE TABLE dbo.Dim_Date
(
    Date_key       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Date PRIMARY KEY,
    Full_Date      DATE NOT NULL,
    Day_Of_Month   INT,
    Month_Number   INT,
    Month_Name     VARCHAR(10),
    Quarter_Number INT,
    Year_Number    INT,
    Academic_Year  VARCHAR(9)
);

-- Q2, Q3 : dropout by program, daytime vs evening
CREATE TABLE dbo.Dim_Course
(
    Course_key  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Course PRIMARY KEY,
    Course_code INT NOT NULL,
    Course_name VARCHAR(80),
    Attendance  VARCHAR(10)
);

-- Q12 : age, gender, demographic profile
CREATE TABLE dbo.Dim_Student
(
    Student_key       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Student PRIMARY KEY,
    Student_ID        VARCHAR(50) NOT NULL,
    Gender            VARCHAR(10),
    Marital_status    VARCHAR(20),
    Age_at_enrollment INT,
    Age_group         VARCHAR(10),
    Nationality VARCHAR(20),
    International     VARCHAR(7),
    Displaced         VARCHAR(7),
    Special_needs     VARCHAR(7)
);

-- Q12 : admission grade, how the student entered
CREATE TABLE dbo.Dim_Admission
(
    Admission_key                INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Admission PRIMARY KEY,
    Application_mode             VARCHAR(80),
    Application_order            INT,
    Previous_qualification_level VARCHAR(20)
);

-- Q8, Q9, Q10, Q11 : scholarship, tuition, debtor, parents' education
CREATE TABLE dbo.Dim_Socioeconomic
(
    Socio_key              INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dim_Socioeconomic PRIMARY KEY,
    Scholarship_holder     VARCHAR(7),
    Debtor                 VARCHAR(7),
    Tuition_up_to_date     VARCHAR(7),
    Mother_education_level VARCHAR(20),
    Father_education_level VARCHAR(20)
);
GO

/* 3. FACT TABLE (grain: one row per student record) */
CREATE TABLE dbo.Fact_Student_Outcome
(
    Outcome_key   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Fact_Student_Outcome PRIMARY KEY,
    Student_key   INT NOT NULL CONSTRAINT FK_Fact_Student   FOREIGN KEY REFERENCES dbo.Dim_Student(Student_key),
    Course_key    INT NOT NULL CONSTRAINT FK_Fact_Course    FOREIGN KEY REFERENCES dbo.Dim_Course(Course_key),
    Admission_key INT NOT NULL CONSTRAINT FK_Fact_Admission FOREIGN KEY REFERENCES dbo.Dim_Admission(Admission_key),
    Socio_key     INT NOT NULL CONSTRAINT FK_Fact_Socio     FOREIGN KEY REFERENCES dbo.Dim_Socioeconomic(Socio_key),
    Date_key INT NULL
    CONSTRAINT FK_Fact_Date
    FOREIGN KEY REFERENCES dbo.Dim_Date(Date_key),

    Outcome_Status VARCHAR(10) NOT NULL,   -- Dropout / Enrolled / Graduate
    Is_Dropout     INT NOT NULL,
    Is_Graduate    INT NOT NULL,
    Is_Enrolled    INT NOT NULL,

    Admission_Grade              DECIMAL(5,1),   -- 0-200
    Previous_Qualification_Grade DECIMAL(5,1),   -- 0-200
    Sem1_Enrolled  INT,
    Sem1_Approved  INT,
    Sem1_Grade     DECIMAL(6,3),                 -- 0-20
    Sem2_Enrolled  INT,
    Sem2_Approved  INT,
    Sem2_Grade     DECIMAL(6,3),                 -- 0-20
    Total_Units_Enrolled INT,
    Total_Units_Approved INT
);
GO
CREATE INDEX IX_Fact_Student ON dbo.Fact_Student_Outcome (Student_key);
CREATE INDEX IX_Fact_Course  ON dbo.Fact_Student_Outcome (Course_key);
CREATE INDEX IX_Fact_Date    ON dbo.Fact_Student_Outcome (Date_key);
GO

/* 4. TRUNCATE BLOCK - paste in the first Execute SQL Task of the SSIS Control Flow
      (fact first; DELETE + RESEED for dimensions referenced by foreign keys) */
/*
DELETE FROM dbo.Fact_Student_Outcome;
DELETE FROM dbo.Dim_Date;
DELETE FROM dbo.Dim_Course;
DELETE FROM dbo.Dim_Student;
DELETE FROM dbo.Dim_Admission;
DELETE FROM dbo.Dim_Socioeconomic;
TRUNCATE TABLE dbo.Stg_Student;

DBCC CHECKIDENT ('dbo.Fact_Student_Outcome', RESEED, 0);
DBCC CHECKIDENT ('dbo.Dim_Date', RESEED, 0);
DBCC CHECKIDENT ('dbo.Dim_Course', RESEED, 0);
DBCC CHECKIDENT ('dbo.Dim_Student', RESEED, 0);
DBCC CHECKIDENT ('dbo.Dim_Admission', RESEED, 0);
DBCC CHECKIDENT ('dbo.Dim_Socioeconomic', RESEED, 0);
*/
SELECT @@SERVERNAME AS ServerName;
SELECT @@SERVERNAME AS server_name, DB_NAME() AS current_db;
SELECT COUNT(*) AS total_rows,                                                       -- 4424
       COUNT(DISTINCT Student_ID) AS distinct_students,                              -- 4424
       SUM(CASE WHEN Graduation_Date IS NULL THEN 1 ELSE 0 END) AS no_grad_date,     -- 2215
       SUM(CASE WHEN Withdrawal_Date IS NULL THEN 1 ELSE 0 END) AS no_withdraw_date  -- 3003
FROM dbo.Stg_Student;

SELECT TOP 3 Student_ID, Sem1_enrolled, Sem1_approved, Sem2_enrolled, Sem2_approved
FROM dbo.Stg_Student ORDER BY Student_ID;   -- STU0001 all 0; STU0002: 6, 6, 6, 6
EXEC sp_MSforeachdb 'IF OBJECT_ID(''[?].dbo.Stg_Student'') IS NOT NULL
    SELECT ''?'' AS db, COUNT(*) AS rows_found FROM [?].dbo.Stg_Student';