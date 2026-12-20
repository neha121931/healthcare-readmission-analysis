
/*
============================================================
PROJECT: Hospital Readmission & Patient Stay Analysis
DATASET: UCI Diabetes 130-US Hospitals (1999–2008)
TOOL: Microsoft SQL Server
============================================================

BUSINESS OBJECTIVE:
Identify patterns associated with hospital readmissions
and examine how length of hospital stay varies across
patient encounters.

MAIN RESEARCH QUESTION:
What patterns are associated with hospital readmissions,
and how does length of stay vary across patient encounters?

IMPORTANT:
This is an educational analysis of a de-identified dataset.
Association does not establish causation.
*/


/*============================================================
  STEP 1: CREATE AND SELECT DATABASE
============================================================*/

IF DB_ID('Healthcare_Readmission_Analysis') IS NULL
BEGIN
    CREATE DATABASE Healthcare_Readmission_Analysis;
END;
GO

USE Healthcare_Readmission_Analysis;
GO


/*============================================================
  STEP 2: CREATE RAW DATA TABLE
  Store imported CSV values as text initially.
  Cleaning and data type conversion will happen later.
============================================================*/

IF OBJECT_ID('dbo.diabetic_data_raw', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.diabetic_data_raw
    (
        encounter_id NVARCHAR(50),
        patient_nbr NVARCHAR(50),
        race NVARCHAR(100),
        gender NVARCHAR(50),
        age NVARCHAR(50),
        weight NVARCHAR(50),
        admission_type_id NVARCHAR(50),
        discharge_disposition_id NVARCHAR(50),
        admission_source_id NVARCHAR(50),
        time_in_hospital NVARCHAR(50),
        payer_code NVARCHAR(50),
        medical_specialty NVARCHAR(100),
        num_lab_procedures NVARCHAR(50),
        num_procedures NVARCHAR(50),
        num_medications NVARCHAR(50),
        number_outpatient NVARCHAR(50),
        number_emergency NVARCHAR(50),
        number_inpatient NVARCHAR(50),
        diag_1 NVARCHAR(50),
        diag_2 NVARCHAR(50),
        diag_3 NVARCHAR(50),
        number_diagnoses NVARCHAR(50),
        max_glu_serum NVARCHAR(50),
        A1Cresult NVARCHAR(50),
        metformin NVARCHAR(50),
        repaglinide NVARCHAR(50),
        nateglinide NVARCHAR(50),
        chlorpropamide NVARCHAR(50),
        glimepiride NVARCHAR(50),
        acetohexamide NVARCHAR(50),
        glipizide NVARCHAR(50),
        glyburide NVARCHAR(50),
        tolbutamide NVARCHAR(50),
        pioglitazone NVARCHAR(50),
        rosiglitazone NVARCHAR(50),
        acarbose NVARCHAR(50),
        miglitol NVARCHAR(50),
        troglitazone NVARCHAR(50),
        tolazamide NVARCHAR(50),
        examide NVARCHAR(50),
        citoglipton NVARCHAR(50),
        insulin NVARCHAR(50),
        glyburide_metformin NVARCHAR(50),
        glipizide_metformin NVARCHAR(50),
        glimepiride_pioglitazone NVARCHAR(50),
        metformin_rosiglitazone NVARCHAR(50),
        metformin_pioglitazone NVARCHAR(50),
        [change] NVARCHAR(50),
        diabetesMed NVARCHAR(50),
        readmitted NVARCHAR(50)
    );
END;
GO


/*============================================================
  STEP 3: IMPORT RAW CSV DATA
  FIRSTROW = 2 skips the CSV header.
  FORMAT = CSV handles quoted CSV fields.
============================================================*/

BULK INSERT dbo.diabetic_data_raw
FROM 'D:\SQLData\diabetic_data.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO


/*============================================================
  STEP 4: VERIFY RAW DATA IMPORT

  Objective:
  Confirm that all patient encounter records were imported
  successfully and inspect sample records.
============================================================*/

-- Check the total number of imported patient encounters
SELECT
    COUNT(*) AS Total_Records
FROM dbo.diabetic_data_raw;


-- Display the first 10 records to verify the imported data
SELECT TOP 10 *
FROM dbo.diabetic_data_raw;
GO

/*============================================================
  STEP 5: CHECK FOR DUPLICATE ENCOUNTERS

  Compare total rows with unique encounter IDs.
============================================================*/

-- Count unique patient encounters
SELECT
    COUNT(DISTINCT encounter_id) AS Unique_Encounters
FROM dbo.diabetic_data_raw;


-- Count total imported rows
SELECT
    COUNT(*) AS Total_Records
FROM dbo.diabetic_data_raw;

/*============================================================
  STEP 6: IDENTIFY DUPLICATE ENCOUNTER IDs

  Check how many times each encounter ID appears.
============================================================*/

SELECT
    encounter_id,
    COUNT(*) AS Occurrence_Count
FROM dbo.diabetic_data_raw
GROUP BY encounter_id
HAVING COUNT(*) > 1
ORDER BY Occurrence_Count DESC;

-- Verify that the raw patient data table exists
SELECT COUNT(*) AS Total_Records
FROM dbo.diabetic_data_raw;

/*============================================================
  STEP 7: VERIFY EXACT DUPLICATE ROWS

  Purpose:
  Compare total rows against completely distinct rows.
  This helps confirm whether the second import duplicated
  the original records exactly.
============================================================*/

USE Healthcare_Readmission_Analysis;
GO

SELECT
    COUNT(*) AS Distinct_Rows
FROM
(
    SELECT DISTINCT *
    FROM dbo.diabetic_data_raw
) AS Unique_Records;
GO

/*============================================================
  STEP 8: CREATE CLEANED DATA TABLE

  Purpose:
  Remove exact duplicate rows from the raw imported data.
  Preserve the original raw table for audit and comparison.
============================================================*/

-- Remove an existing cleaned table if this step is rerun
IF OBJECT_ID('dbo.diabetic_data_cleaned', 'U') IS NOT NULL
    DROP TABLE dbo.diabetic_data_cleaned;
GO

-- Create a cleaned table containing unique records
SELECT DISTINCT *
INTO dbo.diabetic_data_cleaned
FROM dbo.diabetic_data_raw;
GO

-- Verify the cleaned record count
SELECT
    COUNT(*) AS Cleaned_Records
FROM dbo.diabetic_data_cleaned;
GO


/*============================================================
  STEP 9: CHECK MISSING-VALUE MARKERS

  Purpose:
  Count '?' values in important categorical columns.
  These values will be handled during data cleaning.
============================================================*/

SELECT
    SUM(CASE WHEN race = '?' THEN 1 ELSE 0 END) AS Missing_Race,
    SUM(CASE WHEN weight = '?' THEN 1 ELSE 0 END) AS Missing_Weight,
    SUM(CASE WHEN payer_code = '?' THEN 1 ELSE 0 END) AS Missing_Payer_Code,
    SUM(CASE WHEN medical_specialty = '?' THEN 1 ELSE 0 END) AS Missing_Medical_Specialty,
    SUM(CASE WHEN diag_1 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_1,
    SUM(CASE WHEN diag_2 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_2,
    SUM(CASE WHEN diag_3 = '?' THEN 1 ELSE 0 END) AS Missing_Diag_3
FROM dbo.diabetic_data_cleaned;
GO



/*============================================================
  STEP 10: CHECK MISSING VALUES IN ADDITIONAL COLUMNS

  Purpose:
  Identify missing-value markers in glucose, A1C and
  other important fields.
============================================================*/

SELECT
    SUM(CASE WHEN max_glu_serum = '?' THEN 1 ELSE 0 END) AS Missing_Glucose,
    SUM(CASE WHEN A1Cresult = '?' THEN 1 ELSE 0 END) AS Missing_A1C,
    SUM(CASE WHEN age = '?' THEN 1 ELSE 0 END) AS Missing_Age,
    SUM(CASE WHEN gender = '?' THEN 1 ELSE 0 END) AS Missing_Gender,
    SUM(CASE WHEN readmitted = '?' THEN 1 ELSE 0 END) AS Missing_Readmission
FROM dbo.diabetic_data_cleaned;
GO

/*============================================================
  STEP 11: CHECK SQL NULL VALUES

  Purpose:
  Determine whether any important columns contain actual
  SQL NULL values rather than '?' markers.
============================================================*/

SELECT
    SUM(CASE WHEN encounter_id IS NULL THEN 1 ELSE 0 END) AS Null_Encounter_ID,
    SUM(CASE WHEN patient_nbr IS NULL THEN 1 ELSE 0 END) AS Null_Patient_ID,
    SUM(CASE WHEN race IS NULL THEN 1 ELSE 0 END) AS Null_Race,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS Null_Age,
    SUM(CASE WHEN time_in_hospital IS NULL THEN 1 ELSE 0 END) AS Null_Stay,
    SUM(CASE WHEN readmitted IS NULL THEN 1 ELSE 0 END) AS Null_Readmission
FROM dbo.diabetic_data_cleaned;
GO

/*============================================================
  STEP 12: READMISSION DISTRIBUTION

  Purpose:
  Count patient encounters by readmission category.
  This establishes the baseline distribution.
============================================================*/


SELECT
    readmitted AS Readmission_Status,
    COUNT(*) AS Total_Encounters,
    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.diabetic_data_cleaned)
        AS DECIMAL(5,2)
    ) AS Percentage
FROM dbo.diabetic_data_cleaned
GROUP BY readmitted
ORDER BY Total_Encounters DESC;
GO

/*============================================================
  STEP 13: HOSPITAL LENGTH OF STAY ANALYSIS

  Purpose:
  Calculate minimum, maximum and average hospital stay.
  Length of stay is measured in days.
============================================================*/

SELECT
    MIN(CAST(time_in_hospital AS INT)) AS Minimum_Stay_Days,
    MAX(CAST(time_in_hospital AS INT)) AS Maximum_Stay_Days,
    AVG(CAST(time_in_hospital AS DECIMAL(10,2))) AS Average_Stay_Days,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned;
GO


/*============================================================
  STEP 14: LENGTH OF STAY BY READMISSION STATUS

  Purpose:
  Compare average hospital stay across the three
  readmission categories.
============================================================*/

SELECT
    readmitted AS Readmission_Status,
    COUNT(*) AS Total_Encounters,
    AVG(CAST(time_in_hospital AS DECIMAL(10,2)))
        AS Average_Stay_Days,
    MIN(CAST(time_in_hospital AS INT))
        AS Minimum_Stay_Days,
    MAX(CAST(time_in_hospital AS INT))
        AS Maximum_Stay_Days
FROM dbo.diabetic_data_cleaned
GROUP BY readmitted
ORDER BY Average_Stay_Days DESC;
GO



/*============================================================
  STEP 15: READMISSION DISTRIBUTION BY AGE GROUP

  Purpose:
  Compare readmission categories across patient age groups.
============================================================*/

SELECT
    age AS Age_Group,
    readmitted AS Readmission_Status,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned
GROUP BY
    age,
    readmitted
ORDER BY
    age,
    readmitted;
GO



/*============================================================
  STEP 16: READMISSION RATE BY AGE GROUP

  Purpose:
  Calculate the percentage of encounters in each age group
  for each readmission category.

  This allows fairer comparison between age groups.
============================================================*/
SELECT
    age AS Age_Group,

    COUNT(*) AS Total_Encounters,

    SUM(CASE
        WHEN readmitted = '<30' THEN 1
        ELSE 0
    END) AS Readmitted_Within_30_Days,

    SUM(CASE
        WHEN readmitted = '>30' THEN 1
        ELSE 0
    END) AS Readmitted_After_30_Days,

    CAST(
        SUM(CASE WHEN readmitted = '<30' THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Readmission_Within_30_Days_Percentage

FROM dbo.diabetic_data_cleaned
GROUP BY age
ORDER BY
    TRY_CONVERT(INT,
        SUBSTRING(age, 2, CHARINDEX('-', age) - 2)
    );
GO


/*============================================================
  STEP 16A: INSPECT READMISSION VALUES

  Purpose:
  Check the actual stored values and their lengths.
============================================================*/

SELECT
    '[' + readmitted + ']' AS Stored_Value,
    LEN(readmitted) AS Value_Length,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned
GROUP BY readmitted
ORDER BY Total_Encounters DESC;
GO


/*============================================================
  STEP 16B: CORRECTED READMISSION RATE BY AGE GROUP

  Purpose:
  Remove hidden newline characters and calculate the
  percentage of encounters readmitted within 30 days.
============================================================*/

SELECT
    age AS Age_Group,

    COUNT(*) AS Total_Encounters,

    SUM(CASE
        WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
        THEN 1 ELSE 0
    END) AS Readmitted_Within_30_Days,

    SUM(CASE
        WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '>30'
        THEN 1 ELSE 0
    END) AS Readmitted_After_30_Days,

    CAST(
        SUM(CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1.0 ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Readmission_Within_30_Days_Percentage

FROM dbo.diabetic_data_cleaned
GROUP BY age
ORDER BY
    TRY_CONVERT(INT,
        SUBSTRING(age, 2, CHARINDEX('-', age) - 2)
    );
GO



/*============================================================
  STEP 17: READMISSION ANALYSIS BY GENDER

  Purpose:
  Compare total encounters and 30-day readmission
  percentages across gender groups.

  Note:
  Remove hidden carriage-return characters from readmitted.
============================================================*/

SELECT
    gender AS Gender,

    COUNT(*) AS Total_Encounters,

    SUM(CASE
        WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
        THEN 1 ELSE 0
    END) AS Readmitted_Within_30_Days,

    CAST(
        SUM(CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1.0 ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Readmission_Within_30_Days_Percentage

FROM dbo.diabetic_data_cleaned
GROUP BY gender
ORDER BY Readmission_Within_30_Days_Percentage DESC;
GO



/*============================================================
  STEP 18: ADMISSION TYPE DISTRIBUTION

  Purpose:
  Count encounters by admission type.
  Inspect the codes before interpreting them.
============================================================*/

SELECT
    admission_type_id AS Admission_Type_ID,
    COUNT(*) AS Total_Encounters
FROM dbo.diabetic_data_cleaned
GROUP BY admission_type_id
ORDER BY Total_Encounters DESC;
GO


/*============================================================
  STEP 19: CREATE ADMISSION TYPE MAPPING TABLE

  Purpose:
  Convert admission type codes into readable descriptions.
============================================================*/
IF OBJECT_ID('dbo.admission_type_mapping', 'U') IS NOT NULL
    DROP TABLE dbo.admission_type_mapping;
GO

CREATE TABLE dbo.admission_type_mapping
(
    admission_type_id INT PRIMARY KEY,
    description NVARCHAR(150)
);
GO

-- Insert official admission type descriptions
INSERT INTO dbo.admission_type_mapping
(admission_type_id, description)
VALUES
(1, 'Emergency'),
(2, 'Urgent'),
(3, 'Elective'),
(4, 'Newborn'),
(5, 'Not Available'),
(6, 'NULL'),
(7, 'Trauma Center'),
(8, 'Not Mapped');
GO

-- Verify admission type mappings
SELECT *
FROM dbo.admission_type_mapping
ORDER BY admission_type_id;
GO

/*============================================================
  STEP 20: CREATE DISCHARGE DISPOSITION MAPPING TABLE

  Purpose:
  Convert discharge disposition codes into readable descriptions.
============================================================*/

USE Healthcare_Readmission_Analysis;
GO

IF OBJECT_ID('dbo.discharge_disposition_mapping', 'U') IS NOT NULL
    DROP TABLE dbo.discharge_disposition_mapping;
GO

CREATE TABLE dbo.discharge_disposition_mapping
(
    discharge_disposition_id INT PRIMARY KEY,
    description NVARCHAR(250)
);
GO

-- Insert discharge disposition descriptions
INSERT INTO dbo.discharge_disposition_mapping
(discharge_disposition_id, description)
VALUES
(1, 'Discharged to home'),
(2, 'Discharged/transferred to another short term hospital'),
(3, 'Discharged/transferred to SNF'),
(4, 'Discharged/transferred to ICF'),
(5, 'Discharged/transferred to another type of inpatient care institution'),
(6, 'Discharged/transferred to home with home health service'),
(7, 'Left AMA'),
(8, 'Discharged/transferred to home under care of Home IV provider'),
(9, 'Admitted as an inpatient to this hospital'),
(10, 'Neonate discharged to another hospital for neonatal aftercare'),
(11, 'Expired'),
(12, 'Still patient or expected to return for outpatient services'),
(13, 'Hospice / home'),
(14, 'Hospice / medical facility'),
(15, 'Discharged/transferred within this institution to Medicare approved swing bed'),
(16, 'Discharged/transferred/referred another institution for outpatient services'),
(17, 'Discharged/transferred/referred to this institution for outpatient services'),
(18, 'NULL'),
(19, 'Expired at home. Medicaid only, hospice.'),
(20, 'Expired in a medical facility. Medicaid only, hospice.'),
(21, 'Expired, place unknown. Medicaid only, hospice.'),
(22, 'Discharged/transferred to another rehab facility including rehab units of a hospital'),
(23, 'Discharged/transferred to a long term care hospital'),
(24, 'Discharged/transferred to a nursing facility certified under Medicaid but not Medicare'),
(25, 'Not Mapped'),
(26, 'Unknown/Invalid'),
(27, 'Discharged/transferred to a federal health care facility'),
(28, 'Discharged/transferred/referred to a psychiatric hospital or psychiatric distinct part unit'),
(29, 'Discharged/transferred to a Critical Access Hospital (CAH)'),
(30, 'Discharged/transferred to another type of health care institution not defined elsewhere');
GO

-- Verify all 30 mappings
SELECT *
FROM dbo.discharge_disposition_mapping
ORDER BY discharge_disposition_id;
GO


/*============================================================
  STEP 21: CREATE ADMISSION SOURCE MAPPING TABLE

  Purpose:
  Convert admission source codes into readable descriptions.
============================================================*/

IF OBJECT_ID('dbo.admission_source_mapping', 'U') IS NOT NULL
    DROP TABLE dbo.admission_source_mapping;
GO

CREATE TABLE dbo.admission_source_mapping
(
    admission_source_id INT PRIMARY KEY,
    description NVARCHAR(200)
);
GO

-- Insert official admission source descriptions
INSERT INTO dbo.admission_source_mapping
(admission_source_id, description)
VALUES
(1, 'Physician Referral'),
(2, 'Clinic Referral'),
(3, 'HMO Referral'),
(4, 'Transfer from a hospital'),
(5, 'Transfer from a Skilled Nursing Facility (SNF)'),
(6, 'Transfer from another health care facility'),
(7, 'Emergency Room'),
(8, 'Court/Law Enforcement'),
(9, 'Not Available'),
(10, 'Transfer from critical access hospital'),
(11, 'Normal Delivery'),
(12, 'Premature Delivery'),
(13, 'Sick Baby'),
(14, 'Extramural Birth'),
(15, 'Not Available'),
(17, 'NULL'),
(18, 'Transfer From Another Home Health Agency'),
(19, 'Readmission to Same Home Health Agency'),
(20, 'Not Mapped'),
(21, 'Unknown/Invalid'),
(22, 'Transfer from hospital inpatient/same facility results in a separate claim'),
(23, 'Born inside this hospital'),
(24, 'Born outside this hospital'),
(25, 'Transfer from Ambulatory Surgery Center'),
(26, 'Transfer from Hospice');
GO

-- Verify admission source mappings
SELECT *
FROM dbo.admission_source_mapping
ORDER BY admission_source_id;
GO

/*============================================================
  STEP 22: CHECK ADMISSION CODE MAPPING COVERAGE

  Purpose:
  Identify admission codes in the patient dataset
  that do not have a matching mapping description.
============================================================*/


-- Check admission type codes
SELECT DISTINCT
    d.admission_type_id
FROM dbo.diabetic_data_cleaned AS d
LEFT JOIN dbo.admission_type_mapping AS m
    ON d.admission_type_id = m.admission_type_id
WHERE m.admission_type_id IS NULL
ORDER BY d.admission_type_id;
GO

-- Check discharge disposition codes
SELECT DISTINCT
    d.discharge_disposition_id
FROM dbo.diabetic_data_cleaned AS d
LEFT JOIN dbo.discharge_disposition_mapping AS m
    ON d.discharge_disposition_id = m.discharge_disposition_id
WHERE m.discharge_disposition_id IS NULL
ORDER BY d.discharge_disposition_id;
GO

-- Check admission source codes
SELECT DISTINCT
    d.admission_source_id
FROM dbo.diabetic_data_cleaned AS d
LEFT JOIN dbo.admission_source_mapping AS m
    ON d.admission_source_id = m.admission_source_id
WHERE m.admission_source_id IS NULL
ORDER BY d.admission_source_id;
GO

/*============================================================
  STEP 23: ADMISSION TYPE DISTRIBUTION

  Purpose:
  Understand how patients were admitted to hospitals.
============================================================*/

SELECT
    m.description AS admission_type,
    COUNT(*) AS total_encounters,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS percentage
FROM dbo.diabetic_data_cleaned AS d
INNER JOIN dbo.admission_type_mapping AS m
    ON d.admission_type_id = m.admission_type_id
GROUP BY m.description
ORDER BY total_encounters DESC;
GO

/*============================================================
  STEP 24: READMISSION RATE BY ADMISSION TYPE

  Purpose:
  Compare readmission rates across different admission types.

  Readmission definition:
  <30 = Readmitted within 30 days.

  Note:
  This is an encounter-level readmission rate.
============================================================*/

SELECT
    m.description AS admission_type,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.admission_type_mapping AS m
    ON d.admission_type_id = m.admission_type_id

GROUP BY m.description

ORDER BY readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 25: READMISSION RATE BY ADMISSION SOURCE

  Purpose:
  Compare 30-day readmission rates based on
  where patients came from before hospital admission.
============================================================*/

SELECT
    m.description AS admission_source,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.admission_source_mapping AS m
    ON d.admission_source_id = m.admission_source_id

GROUP BY m.description

ORDER BY readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 26: READMISSION RATE BY DISCHARGE DISPOSITION

  Purpose:
  Compare 30-day readmission rates based on
  patient discharge destination.
============================================================*/

SELECT
    m.description AS discharge_disposition,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(d.readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.discharge_disposition_mapping AS m
    ON d.discharge_disposition_id = m.discharge_disposition_id

GROUP BY m.description

ORDER BY readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 27: LENGTH OF STAY BY ADMISSION TYPE

  Purpose:
  Compare average hospital stay duration across
  different admission categories.
============================================================*/

SELECT
    m.description AS admission_type,

    COUNT(*) AS total_encounters,

    MIN(d.time_in_hospital) AS minimum_stay_days,

    MAX(d.time_in_hospital) AS maximum_stay_days,

    CAST(
        AVG(CAST(d.time_in_hospital AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS average_stay_days

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.admission_type_mapping AS m
    ON d.admission_type_id = m.admission_type_id

GROUP BY m.description

ORDER BY average_stay_days DESC;
GO

/*============================================================
  STEP 28: LENGTH OF STAY BY DISCHARGE DISPOSITION

  Purpose:
  Compare hospital stay duration across discharge destinations.
============================================================*/

SELECT
    m.description AS discharge_disposition,

    COUNT(*) AS total_encounters,

    CAST(
        AVG(CAST(d.time_in_hospital AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS average_stay_days,

    MIN(d.time_in_hospital) AS minimum_stay_days,

    MAX(d.time_in_hospital) AS maximum_stay_days

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.discharge_disposition_mapping AS m
    ON d.discharge_disposition_id = m.discharge_disposition_id

GROUP BY m.description

ORDER BY average_stay_days DESC;
GO

/*============================================================
  STEP 29A: VALIDATE LENGTH OF STAY BY DISCHARGE DISPOSITION

  Purpose:
  Verify minimum and maximum hospital stay values.
============================================================*/

SELECT
    m.description AS discharge_disposition,
    COUNT(*) AS total_encounters,
    MIN(d.time_in_hospital) AS actual_minimum_stay,
    MAX(d.time_in_hospital) AS actual_maximum_stay,
    CAST(
        AVG(CAST(d.time_in_hospital AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS average_stay_days

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.discharge_disposition_mapping AS m
    ON d.discharge_disposition_id = m.discharge_disposition_id

GROUP BY m.description

ORDER BY average_stay_days DESC;
GO

/*============================================================
  STEP 29B: LENGTH OF STAY BY DISCHARGE DISPOSITION

  Purpose:
  Compare average, minimum and maximum hospital stay.

  Important:
  Convert NVARCHAR values into INT before calculations.
============================================================*/

SELECT
    m.description AS discharge_disposition,

    COUNT(*) AS total_encounters,

    CAST(
        AVG(CAST(d.time_in_hospital AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS average_stay_days,

    MIN(CAST(d.time_in_hospital AS INT)) AS minimum_stay_days,

    MAX(CAST(d.time_in_hospital AS INT)) AS maximum_stay_days

FROM dbo.diabetic_data_cleaned AS d

INNER JOIN dbo.discharge_disposition_mapping AS m
    ON d.discharge_disposition_id = m.discharge_disposition_id

GROUP BY m.description

ORDER BY average_stay_days DESC;
GO


/*============================================================
  STEP 30A: CHECK AGE GROUP VALUES
============================================================*/

SELECT
    age,
    COUNT(*) AS total_encounters
FROM dbo.diabetic_data_cleaned
GROUP BY age
ORDER BY age;
GO

/*============================================================
  STEP 30B: LENGTH OF STAY BY AGE GROUP

  Purpose:
  Compare hospital stay duration across patient age groups.
============================================================*/

SELECT
    age AS age_group,

    COUNT(*) AS total_encounters,

    CAST(
        AVG(CAST(time_in_hospital AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS average_stay_days,

    MIN(CAST(time_in_hospital AS INT)) AS minimum_stay_days,

    MAX(CAST(time_in_hospital AS INT)) AS maximum_stay_days

FROM dbo.diabetic_data_cleaned

GROUP BY age

ORDER BY
    CAST(
        SUBSTRING(
            age,
            2,
            CHARINDEX('-', age) - 2
        ) AS INT
    );
GO

/*============================================================
  STEP 31: READMISSION RATE BY RACE

  Purpose:
  Compare 30-day readmission rates across recorded
  patient race categories.

  Note:
  This analysis describes observed differences only.
============================================================*/

SELECT
    race,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

GROUP BY race

ORDER BY readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 32: READMISSION RATE BY PREVIOUS INPATIENT VISITS

  Purpose:
  Investigate whether previous inpatient visits are
  associated with 30-day readmission rates.
============================================================*/

WITH PatientVisitGroups AS
(
    SELECT
        CASE
            WHEN CAST(number_inpatient AS INT) = 0
                THEN '0 visits'
            WHEN CAST(number_inpatient AS INT) = 1
                THEN '1 visit'
            WHEN CAST(number_inpatient AS INT) = 2
                THEN '2 visits'
            WHEN CAST(number_inpatient AS INT) >= 3
                THEN '3 or more visits'
        END AS previous_inpatient_visits,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    previous_inpatient_visits,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM PatientVisitGroups

GROUP BY previous_inpatient_visits

ORDER BY
    CASE previous_inpatient_visits
        WHEN '0 visits' THEN 1
        WHEN '1 visit' THEN 2
        WHEN '2 visits' THEN 3
        WHEN '3 or more visits' THEN 4
    END;
GO

/*============================================================
  STEP 33: READMISSION RATE BY PREVIOUS EMERGENCY VISITS

  Purpose:
  Investigate the association between previous emergency
  visits and 30-day hospital readmission.
============================================================*/

WITH EmergencyVisitGroups AS
(
    SELECT
        CASE
            WHEN CAST(number_emergency AS INT) = 0
                THEN '0 visits'
            WHEN CAST(number_emergency AS INT) = 1
                THEN '1 visit'
            WHEN CAST(number_emergency AS INT) = 2
                THEN '2 visits'
            WHEN CAST(number_emergency AS INT) >= 3
                THEN '3 or more visits'
        END AS previous_emergency_visits,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    previous_emergency_visits,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM EmergencyVisitGroups

GROUP BY previous_emergency_visits

ORDER BY
    CASE previous_emergency_visits
        WHEN '0 visits' THEN 1
        WHEN '1 visit' THEN 2
        WHEN '2 visits' THEN 3
        WHEN '3 or more visits' THEN 4
    END;
GO

/*============================================================
  STEP 34: READMISSION RATE BY PREVIOUS OUTPATIENT VISITS

  Purpose:
  Compare 30-day readmission rates based on previous
  outpatient visits during the preceding year.
============================================================*/

WITH OutpatientVisitGroups AS
(
    SELECT
        CASE
            WHEN CAST(number_outpatient AS INT) = 0
                THEN '0 visits'
            WHEN CAST(number_outpatient AS INT) = 1
                THEN '1 visit'
            WHEN CAST(number_outpatient AS INT) = 2
                THEN '2 visits'
            WHEN CAST(number_outpatient AS INT) >= 3
                THEN '3 or more visits'
        END AS previous_outpatient_visits,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    previous_outpatient_visits,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM OutpatientVisitGroups

GROUP BY previous_outpatient_visits

ORDER BY
    CASE previous_outpatient_visits
        WHEN '0 visits' THEN 1
        WHEN '1 visit' THEN 2
        WHEN '2 visits' THEN 3
        WHEN '3 or more visits' THEN 4
    END;
GO
/*============================================================
  STEP 35: READMISSION RATE BY NUMBER OF RECORDED DIAGNOSES

  Purpose:
  Compare 30-day readmission rates across encounters
  with zero, one, two, or three recorded diagnoses.
============================================================*/

WITH CleanedDiagnoses AS
(
    SELECT
        NULLIF(TRIM(REPLACE(diag_1, CHAR(13), '')), '?') AS diagnosis_1,
        NULLIF(TRIM(REPLACE(diag_2, CHAR(13), '')), '?') AS diagnosis_2,
        NULLIF(TRIM(REPLACE(diag_3, CHAR(13), '')), '?') AS diagnosis_3,
        readmitted
    FROM dbo.diabetic_data_cleaned
),

DiagnosisGroups AS
(
    SELECT
        CASE
            WHEN
                (CASE WHEN diagnosis_1 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_2 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_3 IS NOT NULL THEN 1 ELSE 0 END) = 0
                THEN '0 diagnoses'

            WHEN
                (CASE WHEN diagnosis_1 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_2 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_3 IS NOT NULL THEN 1 ELSE 0 END) = 1
                THEN '1 diagnosis'

            WHEN
                (CASE WHEN diagnosis_1 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_2 IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN diagnosis_3 IS NOT NULL THEN 1 ELSE 0 END) = 2
                THEN '2 diagnoses'

            ELSE '3 diagnoses'
        END AS diagnosis_group,

        readmitted
    FROM CleanedDiagnoses
)

SELECT
    diagnosis_group,
    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1 ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM DiagnosisGroups
GROUP BY diagnosis_group
ORDER BY
    CASE diagnosis_group
        WHEN '0 diagnoses' THEN 0
        WHEN '1 diagnosis' THEN 1
        WHEN '2 diagnoses' THEN 2
        WHEN '3 diagnoses' THEN 3
    END;
GO

/*============================================================
  STEP 36: VALIDATE DIAGNOSIS GROUP COUNTS

  Purpose:
  Confirm that diagnosis groups account for all
  101,766 encounters.
============================================================*/

SELECT
    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN NULLIF(TRIM(REPLACE(diag_1, CHAR(13), '')), '?') IS NOT NULL
             AND NULLIF(TRIM(REPLACE(diag_2, CHAR(13), '')), '?') IS NULL
             AND NULLIF(TRIM(REPLACE(diag_3, CHAR(13), '')), '?') IS NULL
            THEN 1 ELSE 0
        END
    ) AS one_diagnosis,

    SUM(
        CASE
            WHEN
                CASE WHEN NULLIF(TRIM(REPLACE(diag_1, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN NULLIF(TRIM(REPLACE(diag_2, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN NULLIF(TRIM(REPLACE(diag_3, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END = 2
            THEN 1 ELSE 0
        END
    ) AS two_diagnoses,

    SUM(
        CASE
            WHEN
                CASE WHEN NULLIF(TRIM(REPLACE(diag_1, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN NULLIF(TRIM(REPLACE(diag_2, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN NULLIF(TRIM(REPLACE(diag_3, CHAR(13), '')), '?') IS NOT NULL THEN 1 ELSE 0 END = 3
            THEN 1 ELSE 0
        END
    ) AS three_diagnoses

FROM dbo.diabetic_data_cleaned;
GO


/*============================================================
  STEP 37: READMISSION RATE BY INSULIN TREATMENT

  Purpose:
  Examine the association between insulin treatment
  category and 30-day hospital readmission.
============================================================*/

SELECT
    TRIM(REPLACE(insulin, CHAR(13), '')) AS insulin_treatment,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

GROUP BY
    TRIM(REPLACE(insulin, CHAR(13), ''))

ORDER BY
    readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 38: READMISSION RATE BY DIABETES MEDICATION CHANGE

  Purpose:
  Compare 30-day readmission rates between encounters
  where diabetes medication was changed or not changed.
============================================================*/

SELECT
    TRIM(REPLACE([change], CHAR(13), '')) AS medication_change,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

GROUP BY
    TRIM(REPLACE([change], CHAR(13), ''))

ORDER BY
    readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 39: READMISSION RATE BY NUMBER OF MEDICATIONS

  Purpose:
  Compare 30-day readmission rates across medication
  count groups.
============================================================*/

WITH MedicationGroups AS
(
    SELECT
        CASE
            WHEN CAST(num_medications AS INT) <= 5
                THEN '0-5 medications'
            WHEN CAST(num_medications AS INT) <= 10
                THEN '6-10 medications'
            WHEN CAST(num_medications AS INT) <= 15
                THEN '11-15 medications'
            WHEN CAST(num_medications AS INT) <= 20
                THEN '16-20 medications'
            ELSE 'More than 20 medications'
        END AS medication_group,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    medication_group,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM MedicationGroups

GROUP BY medication_group

ORDER BY
    CASE medication_group
        WHEN '0-5 medications' THEN 1
        WHEN '6-10 medications' THEN 2
        WHEN '11-15 medications' THEN 3
        WHEN '16-20 medications' THEN 4
        WHEN 'More than 20 medications' THEN 5
    END;
GO

/*============================================================
  STEP 40: LENGTH OF STAY BY NUMBER OF MEDICATIONS

  Purpose:
  Compare average hospital stay across medication
  count groups.
============================================================*/

WITH MedicationGroups AS
(
    SELECT
        CASE
            WHEN CAST(num_medications AS INT) <= 5
                THEN '0-5 medications'
            WHEN CAST(num_medications AS INT) <= 10
                THEN '6-10 medications'
            WHEN CAST(num_medications AS INT) <= 15
                THEN '11-15 medications'
            WHEN CAST(num_medications AS INT) <= 20
                THEN '16-20 medications'
            ELSE 'More than 20 medications'
        END AS medication_group,

        CAST(time_in_hospital AS INT) AS length_of_stay

    FROM dbo.diabetic_data_cleaned
)

SELECT
    medication_group,

    COUNT(*) AS total_encounters,

    CAST(AVG(length_of_stay * 1.0) AS DECIMAL(5,2))
        AS average_length_of_stay_days,

    MIN(length_of_stay) AS minimum_stay_days,

    MAX(length_of_stay) AS maximum_stay_days

FROM MedicationGroups

GROUP BY medication_group

ORDER BY
    CASE medication_group
        WHEN '0-5 medications' THEN 1
        WHEN '6-10 medications' THEN 2
        WHEN '11-15 medications' THEN 3
        WHEN '16-20 medications' THEN 4
        WHEN 'More than 20 medications' THEN 5
    END;
GO

/*============================================================
  STEP 41: READMISSION RATE BY AGE GROUP AND GENDER

  Purpose:
  Compare 30-day readmission rates across age groups
  separately for female and male encounters.
============================================================*/

SELECT
    age AS age_group,

    TRIM(REPLACE(gender, CHAR(13), '')) AS gender,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

WHERE TRIM(REPLACE(gender, CHAR(13), ''))
    IN ('Female', 'Male')

GROUP BY
    age,
    TRIM(REPLACE(gender, CHAR(13), ''))

ORDER BY
    CAST(SUBSTRING(age, 2, CHARINDEX('-', age) - 2) AS INT),
    gender;
GO

/*============================================================
  STEP 42: READMISSION RATE BY HbA1C TEST RESULT

  Purpose:
  Compare 30-day readmission rates across HbA1c
  test-result categories.
============================================================*/

SELECT
    TRIM(REPLACE(A1Cresult, CHAR(13), '')) AS HbA1c_result,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

GROUP BY
    TRIM(REPLACE(A1Cresult, CHAR(13), ''))

ORDER BY
    readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 43: READMISSION RATE BY MAXIMUM GLUCOSE SERUM RESULT

  Purpose:
  Compare 30-day readmission rates across glucose
  serum test-result categories.
============================================================*/

SELECT
    TRIM(REPLACE(max_glu_serum, CHAR(13), '')) AS glucose_result,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM dbo.diabetic_data_cleaned

GROUP BY
    TRIM(REPLACE(max_glu_serum, CHAR(13), ''))

ORDER BY
    readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 44: READMISSION RATE BY PRIMARY DIAGNOSIS CATEGORY

  Purpose:
  Group primary diagnosis codes into broad categories
  and compare 30-day readmission rates.

  Note:
  This is a simplified grouping of diagnosis codes.
============================================================*/

WITH DiagnosisCategories AS
(
    SELECT
        CASE
            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 390 AND 459
                 OR TRY_CAST(diag_1 AS FLOAT) = 785
                THEN 'Circulatory'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 460 AND 519
                 OR TRY_CAST(diag_1 AS FLOAT) = 786
                THEN 'Respiratory'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 520 AND 579
                 OR TRY_CAST(diag_1 AS FLOAT) = 787
                THEN 'Digestive'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 250 AND 250.99
                THEN 'Diabetes'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 800 AND 999
                THEN 'Injury and Poisoning'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 710 AND 739
                THEN 'Musculoskeletal'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 580 AND 629
                THEN 'Genitourinary'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 140 AND 239
                THEN 'Neoplasms'

            ELSE 'Other'
        END AS diagnosis_category,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    diagnosis_category,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM DiagnosisCategories

GROUP BY diagnosis_category

ORDER BY readmission_rate_percentage DESC;
GO


/*============================================================
  STEP 45: VALIDATE PRIMARY DIAGNOSIS CATEGORY TOTALS
============================================================*/

WITH DiagnosisCategories AS
(
    SELECT
        CASE
            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 390 AND 459
                 OR TRY_CAST(diag_1 AS FLOAT) = 785
                THEN 'Circulatory'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 460 AND 519
                 OR TRY_CAST(diag_1 AS FLOAT) = 786
                THEN 'Respiratory'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 520 AND 579
                 OR TRY_CAST(diag_1 AS FLOAT) = 787
                THEN 'Digestive'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 250 AND 250.99
                THEN 'Diabetes'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 800 AND 999
                THEN 'Injury and Poisoning'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 710 AND 739
                THEN 'Musculoskeletal'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 580 AND 629
                THEN 'Genitourinary'

            WHEN TRY_CAST(diag_1 AS FLOAT) BETWEEN 140 AND 239
                THEN 'Neoplasms'

            ELSE 'Other'
        END AS diagnosis_category

    FROM dbo.diabetic_data_cleaned
)

SELECT
    COUNT(*) AS total_encounters,
    COUNT(DISTINCT diagnosis_category) AS diagnosis_categories

FROM DiagnosisCategories;
GO

/*============================================================
  STEP 46: READMISSION RATE BY MEDICAL SPECIALTY

  Purpose:
  Compare 30-day readmission rates across medical
  specialties with at least 100 encounters.

  Note:
  '?' represents unavailable specialty information.
============================================================*/

WITH SpecialtyGroups AS
(
    SELECT
        CASE
            WHEN TRIM(REPLACE(medical_specialty, CHAR(13), '')) = '?'
                THEN 'Unknown'
            ELSE TRIM(REPLACE(medical_specialty, CHAR(13), ''))
        END AS medical_specialty,

        readmitted

    FROM dbo.diabetic_data_cleaned
),

SpecialtyAnalysis AS
(
    SELECT
        medical_specialty,

        COUNT(*) AS total_encounters,

        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) AS readmitted_within_30_days

    FROM SpecialtyGroups

    GROUP BY medical_specialty
)

SELECT
    medical_specialty,

    total_encounters,

    readmitted_within_30_days,

    CAST(
        readmitted_within_30_days * 100.0 / total_encounters
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM SpecialtyAnalysis

WHERE total_encounters >= 100

ORDER BY readmission_rate_percentage DESC;
GO

/*============================================================
  STEP 47: READMISSION RATE BY LENGTH OF HOSPITAL STAY

  Purpose:
  Compare 30-day readmission rates across hospital
  stay duration groups.
============================================================*/

WITH StayGroups AS
(
    SELECT
        CASE
            WHEN CAST(time_in_hospital AS INT) BETWEEN 1 AND 2
                THEN '1-2 days'

            WHEN CAST(time_in_hospital AS INT) BETWEEN 3 AND 4
                THEN '3-4 days'

            WHEN CAST(time_in_hospital AS INT) BETWEEN 5 AND 7
                THEN '5-7 days'

            WHEN CAST(time_in_hospital AS INT) BETWEEN 8 AND 10
                THEN '8-10 days'

            ELSE '11-14 days'
        END AS stay_duration,

        readmitted

    FROM dbo.diabetic_data_cleaned
)

SELECT
    stay_duration,

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1
            ELSE 0
        END
    ) AS readmitted_within_30_days,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS readmission_rate_percentage

FROM StayGroups

GROUP BY stay_duration

ORDER BY
    CASE stay_duration
        WHEN '1-2 days' THEN 1
        WHEN '3-4 days' THEN 2
        WHEN '5-7 days' THEN 3
        WHEN '8-10 days' THEN 4
        WHEN '11-14 days' THEN 5
    END;
GO

/*============================================================
  STEP 48: FINAL OVERALL READMISSION DATA VALIDATION

  Purpose:
  Verify encounter totals, readmission categories,
  and overall 30-day readmission rate.
============================================================*/

SELECT

    COUNT(*) AS total_encounters,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
            THEN 1 ELSE 0
        END
    ) AS readmitted_within_30_days,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '>30'
            THEN 1 ELSE 0
        END
    ) AS readmitted_after_30_days,

    SUM(
        CASE
            WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = 'NO'
            THEN 1 ELSE 0
        END
    ) AS not_readmitted,

    CAST(
        SUM(
            CASE
                WHEN TRIM(REPLACE(readmitted, CHAR(13), '')) = '<30'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS overall_30_day_readmission_rate

FROM dbo.diabetic_data_cleaned;
GO

/* STEP 49: Export cleaned healthcare dataset */

SELECT *
FROM dbo.diabetic_data_cleaned;