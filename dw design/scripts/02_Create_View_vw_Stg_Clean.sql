USE Student;
GO

CREATE OR ALTER VIEW dbo.vw_Stg_Clean
AS
WITH n AS
(
    SELECT
        LTRIM(RTRIM(Student_ID))                           AS Student_ID,
        TRY_CAST(Marital_status AS INT)                    AS marital,
        TRY_CAST(Application_mode AS INT)                  AS appmode,
        TRY_CAST(Application_order AS INT)                 AS apporder,
        TRY_CAST(Course AS INT)                            AS course,
        TRY_CAST(Attendance AS INT)                        AS attend,
        TRY_CAST(Previous_qualification AS INT)            AS prevq,
        TRY_CAST(Previous_qualification_grade AS DECIMAL(5,1)) AS prevgrade,
        TRY_CAST(Nationality AS INT)                       AS nat,
        TRY_CAST(Mother_qualification AS INT)              AS motherq,
        TRY_CAST(Father_qualification AS INT)              AS fatherq,
        TRY_CAST(Admission_grade AS DECIMAL(5,1))          AS admgrade,
        TRY_CAST(Displaced AS INT)                         AS displaced,
        TRY_CAST(Special_needs AS INT)                     AS specialneeds,
        TRY_CAST(Debtor AS INT)                            AS debtor,
        TRY_CAST(Tuition_up_to_date AS INT)                AS tuition,
        TRY_CAST(Gender AS INT)                            AS gender,
        TRY_CAST(Scholarship_holder AS INT)                AS scholar,
        TRY_CAST(Age_at_enrollment AS INT)                 AS age,
        TRY_CAST(International AS INT)                     AS intl,
        TRY_CAST(Sem1_enrolled AS INT)                     AS s1e,
        TRY_CAST(Sem1_approved AS INT)                     AS s1a,
        TRY_CAST(Sem1_grade AS FLOAT)                      AS s1g,
        TRY_CAST(Sem2_enrolled AS INT)                     AS s2e,
        TRY_CAST(Sem2_approved AS INT)                     AS s2a,
        TRY_CAST(Sem2_grade AS FLOAT)                      AS s2g,
        LTRIM(RTRIM(Target))                               AS outcome,
        TRY_CONVERT(DATE, LTRIM(RTRIM(Graduation_Date)), 23) AS grad_date,
        TRY_CONVERT(DATE, LTRIM(RTRIM(Withdrawal_Date)), 23) AS wd_date
    FROM dbo.Stg_Student
)
SELECT
    Student_ID,

    -- Dim_Student
    CASE gender WHEN 1 THEN 'Male' WHEN 0 THEN 'Female' END AS Gender,
    CASE marital WHEN 1 THEN 'Single' WHEN 2 THEN 'Married' WHEN 3 THEN 'Widower'
                 WHEN 4 THEN 'Divorced' WHEN 5 THEN 'Facto union'
                 WHEN 6 THEN 'Legally separated' END AS Marital_status,
    age AS Age_at_enrollment,
    CASE WHEN age < 20 THEN '17-19' WHEN age < 25 THEN '20-24'
         WHEN age < 35 THEN '25-34' ELSE '35+' END AS Age_group,
    CASE nat WHEN 1 THEN 'Portuguese' WHEN 2 THEN 'German' WHEN 6 THEN 'Spanish' WHEN 11 THEN 'Italian' WHEN 13 THEN 'Dutch' WHEN 14 THEN 'English' WHEN 17 THEN 'Lithuanian' WHEN 21 THEN 'Angolan' WHEN 22 THEN 'Cape Verdean' WHEN 24 THEN 'Guinean' WHEN 25 THEN 'Mozambican' WHEN 26 THEN 'Santomean' WHEN 32 THEN 'Turkish' WHEN 41 THEN 'Brazilian' WHEN 62 THEN 'Romanian' WHEN 100 THEN 'Moldovan' WHEN 101 THEN 'Mexican' WHEN 103 THEN 'Ukrainian' WHEN 105 THEN 'Russian' WHEN 108 THEN 'Cuban' WHEN 109 THEN 'Colombian' ELSE 'Other' END AS Nationality,
    CASE intl WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS International,
    CASE displaced WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS Displaced,
    CASE specialneeds WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS Special_needs,

    -- Dim_Course
    course AS Course_code,
    CASE course
        WHEN 33   THEN 'Biofuel Production Technologies'
        WHEN 171  THEN 'Animation and Multimedia Design'
        WHEN 8014 THEN 'Social Service (evening attendance)'
        WHEN 9003 THEN 'Agronomy'
        WHEN 9070 THEN 'Communication Design'
        WHEN 9085 THEN 'Veterinary Nursing'
        WHEN 9119 THEN 'Informatics Engineering'
        WHEN 9130 THEN 'Equinculture'
        WHEN 9147 THEN 'Management'
        WHEN 9238 THEN 'Social Service'
        WHEN 9254 THEN 'Tourism'
        WHEN 9500 THEN 'Nursing'
        WHEN 9556 THEN 'Oral Hygiene'
        WHEN 9670 THEN 'Advertising and Marketing Management'
        WHEN 9773 THEN 'Journalism and Communication'
        WHEN 9853 THEN 'Basic Education'
        WHEN 9991 THEN 'Management (evening attendance)' END AS Course_name,
    CASE attend WHEN 1 THEN 'Daytime' WHEN 0 THEN 'Evening' END AS Attendance,

    -- Dim_Admission
    CASE appmode
        WHEN 1  THEN '1st phase - general contingent'
        WHEN 2  THEN 'Ordinance No. 612/93'
        WHEN 5  THEN '1st phase - special contingent (Azores Island)'
        WHEN 7  THEN 'Holders of other higher courses'
        WHEN 10 THEN 'Ordinance No. 854-B/99'
        WHEN 15 THEN 'International student (bachelor)'
        WHEN 16 THEN '1st phase - special contingent (Madeira Island)'
        WHEN 17 THEN '2nd phase - general contingent'
        WHEN 18 THEN '3rd phase - general contingent'
        WHEN 26 THEN 'Ordinance No. 533-A/99, item b2) (Different Plan)'
        WHEN 27 THEN 'Ordinance No. 533-A/99, item b3 (Other Institution)'
        WHEN 39 THEN 'Over 23 years old'
        WHEN 42 THEN 'Transfer'
        WHEN 43 THEN 'Change of course'
        WHEN 44 THEN 'Technological specialization diploma holders'
        WHEN 51 THEN 'Change of institution/course'
        WHEN 53 THEN 'Short cycle diploma holders'
        WHEN 57 THEN 'Change of institution/course (International)' END AS Application_mode,
    apporder AS Application_order,
    CASE WHEN prevq IN (19,38) THEN 'Basic'
         WHEN prevq IN (1,9,10,12,14,15) THEN 'Secondary'
         WHEN prevq IN (2,3,4,5,6,39,40,42,43) THEN 'Higher'
         ELSE 'Unknown' END AS Previous_qualification_level,

    -- Dim_Socioeconomic
    CASE scholar WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS Scholarship_holder,
    CASE debtor  WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS Debtor,
    CASE tuition WHEN 1 THEN 'Yes' WHEN 0 THEN 'No' END AS Tuition_up_to_date,
    CASE WHEN motherq = 34 THEN 'Unknown'
         WHEN motherq IN (35,36,37) THEN 'Primary or less'
         WHEN motherq IN (11,19,26,27,29,30,38) THEN 'Basic'
         WHEN motherq IN (1,9,10,12,13,14,18,20,22,25,31,33) THEN 'Secondary'
         WHEN motherq IN (2,3,4,5,6,39,40,41,42,43,44) THEN 'Higher'
         ELSE 'Unknown' END AS Mother_education_level,
    CASE WHEN fatherq = 34 THEN 'Unknown'
         WHEN fatherq IN (35,36,37) THEN 'Primary or less'
         WHEN fatherq IN (11,19,26,27,29,30,38) THEN 'Basic'
         WHEN fatherq IN (1,9,10,12,13,14,18,20,22,25,31,33) THEN 'Secondary'
         WHEN fatherq IN (2,3,4,5,6,39,40,41,42,43,44) THEN 'Higher'
         ELSE 'Unknown' END AS Father_education_level,

    -- Fact (for later)
    outcome AS Outcome_Status,
    CASE WHEN outcome = 'Dropout'  THEN 1 ELSE 0 END AS Is_Dropout,
    CASE WHEN outcome = 'Graduate' THEN 1 ELSE 0 END AS Is_Graduate,
    CASE WHEN outcome = 'Enrolled' THEN 1 ELSE 0 END AS Is_Enrolled,
    admgrade  AS Admission_Grade,
    prevgrade AS Previous_Qualification_Grade,
    s1e AS Sem1_Enrolled, s1a AS Sem1_Approved,
    CASE WHEN s1e = 0 THEN NULL
         ELSE CAST(ROUND(s1g, 3) AS DECIMAL(6,3)) END AS Sem1_Grade,
    s2e AS Sem2_Enrolled, s2a AS Sem2_Approved,
    CASE WHEN s2e = 0 THEN NULL
         ELSE CAST(ROUND(s2g, 3) AS DECIMAL(6,3)) END AS Sem2_Grade,
    s1e + s2e AS Total_Units_Enrolled,
    s1a + s2a AS Total_Units_Approved,
    CASE outcome WHEN 'Graduate' THEN grad_date
                 WHEN 'Dropout'  THEN wd_date END AS Outcome_Date
FROM n;
GO
SELECT COUNT(*)                                        AS total_rows,        -- 4424
       SUM(CASE WHEN Gender IS NULL OR Marital_status IS NULL
                  OR Course_name IS NULL OR Application_mode IS NULL
                  OR Attendance IS NULL THEN 1 ELSE 0 END) AS bad_decodes,   -- 0
       SUM(CASE WHEN Sem1_Grade IS NULL THEN 1 ELSE 0 END) AS sem1_null,     -- 180
       SUM(CASE WHEN Sem2_Grade IS NULL THEN 1 ELSE 0 END) AS sem2_null,     -- 180
       SUM(CASE WHEN Outcome_Date IS NULL THEN 1 ELSE 0 END) AS no_date,     -- 794
       SUM(Is_Dropout + Is_Graduate + Is_Enrolled)     AS flags_sum          -- 4424
FROM dbo.vw_Stg_Clean;