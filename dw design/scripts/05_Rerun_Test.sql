SELECT 'Stg_Student'        AS tbl, COUNT(*) AS n, NULL AS max_key FROM dbo.Stg_Student
UNION ALL SELECT 'Dim_Date',          COUNT(*), MAX(Date_key)      FROM dbo.Dim_Date
UNION ALL SELECT 'Dim_Course',        COUNT(*), MAX(Course_key)    FROM dbo.Dim_Course
UNION ALL SELECT 'Dim_Student',       COUNT(*), MAX(Student_key)   FROM dbo.Dim_Student
UNION ALL SELECT 'Dim_Admission',     COUNT(*), MAX(Admission_key) FROM dbo.Dim_Admission
UNION ALL SELECT 'Dim_Socioeconomic', COUNT(*), MAX(Socio_key)     FROM dbo.Dim_Socioeconomic
UNION ALL SELECT 'Fact',              COUNT(*), MAX(Outcome_key)   FROM dbo.Fact_Student_Outcome;