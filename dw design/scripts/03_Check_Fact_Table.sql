SELECT COUNT(*)                                               AS fact_rows,       -- 4424
       SUM(Is_Dropout)                                        AS dropouts,        -- 1421
       SUM(Is_Graduate)                                       AS graduates,       -- 2209
       SUM(Is_Enrolled)                                       AS enrolled,        -- 794
       SUM(CASE WHEN Date_key IS NULL THEN 1 ELSE 0 END)      AS no_date,         -- 794
       SUM(CASE WHEN Student_key IS NULL OR Course_key IS NULL
                  OR Admission_key IS NULL OR Socio_key IS NULL THEN 1 ELSE 0 END) AS missing_keys, -- 0
       SUM(CASE WHEN Sem1_Grade IS NULL THEN 1 ELSE 0 END)    AS sem1_null,       -- 180
       SUM(CASE WHEN Sem2_Grade IS NULL THEN 1 ELSE 0 END)    AS sem2_null        -- 180
FROM dbo.Fact_Student_Outcome;