WITH r AS
(
    SELECT 'Dim_Date' AS target,
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean WHERE Outcome_Date IS NOT NULL) AS rows_read,
           (SELECT COUNT(DISTINCT Outcome_Date) FROM dbo.vw_Stg_Clean)            AS rows_expected,
           (SELECT COUNT(*) FROM dbo.Dim_Date)                                    AS rows_loaded
    UNION ALL
    SELECT 'Dim_Course',
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM (SELECT DISTINCT Course_code, Course_name, Attendance FROM dbo.vw_Stg_Clean) x),
           (SELECT COUNT(*) FROM dbo.Dim_Course)
    UNION ALL
    SELECT 'Dim_Student',
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(DISTINCT Student_ID) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM dbo.Dim_Student)
    UNION ALL
    SELECT 'Dim_Admission',
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM (SELECT DISTINCT Application_mode, Application_order, Previous_qualification_level FROM dbo.vw_Stg_Clean) x),
           (SELECT COUNT(*) FROM dbo.Dim_Admission)
    UNION ALL
    SELECT 'Dim_Socioeconomic',
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM (SELECT DISTINCT Scholarship_holder, Debtor, Tuition_up_to_date, Mother_education_level, Father_education_level FROM dbo.vw_Stg_Clean) x),
           (SELECT COUNT(*) FROM dbo.Dim_Socioeconomic)
    UNION ALL
    SELECT 'Fact_Student_Outcome',
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM dbo.vw_Stg_Clean),
           (SELECT COUNT(*) FROM dbo.Fact_Student_Outcome)
)
SELECT target, rows_read, rows_expected, rows_loaded,
       rows_expected - rows_loaded AS rows_rejected_or_lost
FROM r;