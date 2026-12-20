USE Healthcare_Readmission_Analysis;
GO

-- 1. Overall Readmission Summary
SELECT
    COUNT(*) AS Total_Encounters,
    SUM(readmitted_30_days) AS Readmitted_Within_30_Days,
    COUNT(*) - SUM(readmitted_30_days) AS Not_Readmitted_Within_30_Days,
    CAST(AVG(CAST(readmitted_30_days AS FLOAT)) * 100
         AS DECIMAL(5,2)) AS Readmission_Rate_Percentage
FROM dbo.diabetes_readmission_cleaned;


-- 2. Readmission by Previous Inpatient Visits
SELECT
    CASE
        WHEN number_inpatient = 0 THEN '0'
        WHEN number_inpatient = 1 THEN '1'
        WHEN number_inpatient = 2 THEN '2'
        ELSE '3+'
    END AS Inpatient_Visit_Group,
    COUNT(*) AS Total_Encounters,
    SUM(readmitted_30_days) AS Readmitted_Encounters,
    CAST(AVG(CAST(readmitted_30_days AS FLOAT)) * 100
         AS DECIMAL(5,2)) AS Readmission_Rate_Percentage
FROM dbo.diabetes_readmission_cleaned
GROUP BY
    CASE
        WHEN number_inpatient = 0 THEN '0'
        WHEN number_inpatient = 1 THEN '1'
        WHEN number_inpatient = 2 THEN '2'
        ELSE '3+'
    END
ORDER BY
    CASE
        WHEN number_inpatient = 0 THEN 0
        WHEN number_inpatient = 1 THEN 1
        WHEN number_inpatient = 2 THEN 2
        ELSE 3
    END;


-- 3. Readmission by Previous Emergency Visits
SELECT
    CASE
        WHEN number_emergency = 0 THEN '0'
        WHEN number_emergency = 1 THEN '1'
        WHEN number_emergency = 2 THEN '2'
        ELSE '3+'
    END AS Emergency_Visit_Group,
    COUNT(*) AS Total_Encounters,
    SUM(readmitted_30_days) AS Readmitted_Encounters,
    CAST(AVG(CAST(readmitted_30_days AS FLOAT)) * 100
         AS DECIMAL(5,2)) AS Readmission_Rate_Percentage
FROM dbo.diabetes_readmission_cleaned
GROUP BY
    CASE
        WHEN number_emergency = 0 THEN '0'
        WHEN number_emergency = 1 THEN '1'
        WHEN number_emergency = 2 THEN '2'
        ELSE '3+'
    END
ORDER BY
    CASE
        WHEN number_emergency = 0 THEN 0
        WHEN number_emergency = 1 THEN 1
        WHEN number_emergency = 2 THEN 2
        ELSE 3
    END;
