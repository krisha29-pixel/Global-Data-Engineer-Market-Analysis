GLOBAL DATA ENGINEER MARKET DASHBOARD
This file provides instructions for setting up and running the Global Data Engineer Market Dashboard, an interactive data-driven application developed using the R Shiny framework. The dashboard analyzes LinkedIn job postings to uncover key trends in global demand, geography, and skill distribution for Data Engineer roles.

---

## SYSTEM REQUIREMENTS AND DEPENDENCIES

The application requires an R environment (preferably RStudio) with the following R packages installed.

REQUIRED R PACKAGES:

1. shiny (Min. Version: 1.8.0)
   Functionality: Core component for building interactive web dashboards.
2. tidyverse (Min. Version: 2.0.0)
   Functionality: Collection of R packages (dplyr, ggplot2, tidyr) for data manipulation and visualization.
3. stringr (Min. Version: 1.5.0)
   Functionality: Used for consistent string cleaning and standardization of text fields.
4. dplyr (Min. Version: 1.1.0)
   Functionality: Enables efficient data wrangling and grouping operations.
5. ggplot2 (Min. Version: 3.5.0)
   Functionality: Used to generate professional-quality plots for insights visualization.

INSTALLATION:
All necessary packages can be installed from CRAN using the following R command:
install.packages(c("shiny", "tidyverse", "stringr", "dplyr", "ggplot2"))

---

## DATA SOURCE AND PREPROCESSING

The dashboard operates on a single, preprocessed data file derived from the LinkedIn Data Engineer Job Postings dataset (available on Kaggle).
No external API or runtime web scraping is required — the data is read directly from a cached .csv file.

CACHED DATA FILE:
postings.csv – The main dataset containing job-related attributes such as job title, company, location, job level, job type, and required skills.

DATA CLEANING AND PREPROCESSING WORKFLOW:
All data cleaning steps are integrated within the Shiny script (app.R).
Key transformations include:

1. Column Standardization: Renaming inconsistent column names (job level, job_type, search_country).
2. Text Normalization: Trimming whitespace, fixing inconsistent capitalization, and handling missing values.
3. Categorical Recoding: Consolidating job levels and job types into standard categories (e.g., Remote, Hybrid, Onsite).
4. Skill Extraction: Tokenizing the job_skills column to identify the top 15 globally demanded skills.
5. Geographical Cleanup: Ensuring valid search_city and search_country values for visualization.

---

## DEPLOYMENT AND EXECUTION

The interactive dashboard is compiled and launched through the app.R script.

EXECUTION PROCEDURE:

1. File Placement: Ensure both the Shiny application file (app.R) and the dataset (postings.csv) are placed in the same directory.
2. Launch RStudio: Open RStudio and set the working directory to the folder containing both files.
3. Run Application: In RStudio, open app.R and click the Run App button (or run shiny::runApp("app.R") in the console).

The dashboard will launch locally and open automatically in your browser or within the RStudio Viewer pane.

---

## DASHBOARD MODULES

The dashboard consists of three primary analytical tabs:

1. About Panel:
   Provides an overview of the project’s objectives, dataset source, methodology, and structure.

2. Global Demand & Skills Panel:
   Visualizes:

   * Top 15 countries and cities by job posting volume
   * Top 15 globally demanded technical skills

3. Regional & Type Analysis Panel:
   Allows interactive filtering by country and job level to explore:

   * Top 15 most in-demand skills by region
   * Job type distribution (Remote / Hybrid / Onsite) by experience level

---

## ENVIRONMENT AND VERSION DETAILS

R Version: 4.0.0 or higher
shiny: 1.9.1
tidyverse: 2.0.0
stringr: 1.5.1
dplyr: 1.1.4
ggplot2: 3.5.1

---

## DATA LICENSE AND USAGE

Dataset: LinkedIn Data Engineer Job Postings Dataset (Kaggle, 2023)
Licensed under Kaggle’s Dataset Terms of Use.
This project is for academic and educational purposes only as part of the Data Science Lab I (MTH208A) course at IIT Kanpur.

---

## CREDITS AND ACKNOWLEDGEMENTS

Authors: Krisha Gothi, Tanya Nailwal, Soham Sarkar
Institution: Indian Institute of Technology, Kanpur
Course: MTH208A – Data Science Lab I
Submission: November 2025

---
