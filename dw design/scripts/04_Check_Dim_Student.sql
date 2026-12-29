ALTER TABLE dbo.Dim_Student ALTER COLUMN Nationality_group VARCHAR(20);
EXEC sp_rename 'dbo.Dim_Student.Nationality_group', 'Nationality', 'COLUMN';

SELECT Nationality, COUNT(*) AS students
FROM dbo.Dim_Student
GROUP BY Nationality
ORDER BY students DESC;

SELECT Student_ID, Gender, Marital_status, Age_at_enrollment, Age_group,
       Nationality, International, Displaced, Special_needs
FROM dbo.vw_Stg_Clean
EXCEPT
SELECT Student_ID, Gender, Marital_status, Age_at_enrollment, Age_group,
       Nationality, International, Displaced, Special_needs
FROM dbo.Dim_Student;