# Diabetes Hospital Readmission Analysis

## Project Overview

This project explores factors associated with 30-day hospital readmission among patients with diabetes using hospital encounter data.

The goal is to understand how patient characteristics, previous hospital visits, length of stay, diagnosis count, and medication-related factors are associated with readmission rates.

## Business Question

**Which patient and hospital-related factors are associated with 30-day hospital readmission?**

## Tools & Technologies

- **SQL Server (SSMS):** Database creation, data import, data cleaning, data validation, exploratory data analysis, grouping, aggregation, and readmission analysis.
- **Python (Google Colab):** Data preparation and exploratory analysis.
- **Power BI:** Interactive dashboard development and data visualization.

## Dataset

- Dataset: Diabetes 130-US Hospitals for Years 1999–2008.
- Total hospital encounters: 101,766.
- Unique patients: 71,518.
- Each row represents a hospital encounter, not necessarily a unique patient.

## Dataset Source

The dataset used in this project is the Diabetes 130-US Hospitals dataset (1999–2008).

Source: [UCI Machine Learning Repository – Diabetes 130-US Hospitals](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999+2008)

## Data Preparation

The analysis included:

- Examining missing values and data quality.
- Preparing the 30-day readmission target variable.
- Creating patient age groups and hospital stay groups.
- Grouping previous inpatient and emergency visits.
- Validating encounter counts and readmission rates.

## Key Findings

- Overall 30-day readmission rate was **11.16%**.
- Encounters involving patients with 3 or more previous inpatient visits had a readmission rate of **25.66%**.
- Encounters involving patients with 3 or more previous emergency visits had a readmission rate of **24.94%**.
- Readmission rates generally increased across longer hospital stays.
- Encounters with a higher number of diagnoses also showed higher readmission rates.

## Power BI Dashboard

The report contains two pages:

1. **Readmission Overview** – Overall KPIs and readmission patterns across age groups, diabetes medication status, medical specialty, and admission source.
   [Readmission Overview](readmission_overview.png)
2. **Readmission Factors** – Readmission rates by previous hospital visits, length of stay, number of diagnoses, medication count, insulin treatment, and race.
   [Readmission Factors](readmission_factors.png)

## Important Limitation

This project uses descriptive analysis to identify associations. The observed differences do not establish causation or prove that any individual factor directly causes readmission.

## Project Objective

This project demonstrates practical skills in data cleaning, SQL analysis, exploratory data analysis, KPI development, and Power BI dashboard creation.

## Project Structure

healthcare-readmission-analysis/
│
├── sql/
│   └── Healthcare_Readmission_Analysis.sql
│
├── Healthcare_Readmission_Analysis.ipynb
├── Diabetes_Hospital_Readmission_Analysis.pdf
├── readmission_overview.png
├── readmission_factors.png
└── README.md
