# CropMonitor Innovation — Live Streamlit Dashboard

## 1. Overview

CropMonitor includes a Streamlit dashboard connected directly to the project's Oracle AI Database 26ai schema.

The dashboard provides interactive analysis of Rwanda Seasonal Agricultural Survey 2024 data using live Oracle database views. It does not use mock or hard-coded survey results.

**Student:** ISHIMWE Kevin  
**Student ID:** 20251SEN015  
**Group:** B  
**Project:** CropMonitor — Rwanda Crop Production and Post-Harvest Loss Monitoring System

## 2. Technology Used

- Python 3.9.6
- Streamlit 1.50.0
- Pandas 2.3.3
- python-oracledb 3.4.2
- Oracle AI Database 26ai

## 3. Database Connection

The dashboard connects to the Oracle database using environment variables:

- `CROPMON_USER`
- `CROPMON_PASSWORD`
- `CROPMON_DSN`

The application reads these Oracle views:

- `VW_CROP_PRODUCTION_SUMMARY`
- `VW_LOSS_STAGE_SUMMARY`

Database credentials are stored in environment variables and must not be committed to GitHub.

## 4. Dashboard Features

- Displays sample harvest quantity.
- Shows farmer-crop record counts and distinct crops.
- Provides harvest analysis by crop and district.
- Supports year, season, province, district, and crop filtering where applicable.
- Displays post-harvest loss analysis by stage, cause, and geography.
- Presents database results through interactive charts and tables.

## 5. How to Run

From the repository root, install the required packages:

```bash
python3 -m pip install streamlit pandas oracledb
```

Set the database connection variables in the terminal:

```bash
export CROPMON_USER='YOUR_ORACLE_USERNAME'
export CROPMON_PASSWORD='YOUR_ORACLE_PASSWORD'
export CROPMON_DSN='tcps://db.freesql.com:2484/26ai_un3c1'
```

Start the dashboard:

```bash
python3 -m streamlit run dashboard/app.py
```

Open the local address displayed by Streamlit, normally:

`http://localhost:8501`

## 6. Security and Business Rules

The dashboard connects to the Oracle schema using database credentials supplied through environment variables. Database business rules remain implemented in PL/SQL and database triggers.

The dashboard is an analytical interface; it does not replace the database security controls.

## 7. Screenshots

Live dashboard evidence is stored in:

`innovation/screenshots/`

The screenshots demonstrate the running dashboard and its connection to real Oracle database data.

## 8. Data Interpretation

Dashboard totals are descriptive sample summaries and must not be interpreted as national estimates. Farmer-crop and plot-crop records represent different data grains and must not be combined in a way that causes double counting.

## 9. Source Code

The Streamlit application source code is maintained at:

`dashboard/app.py`

The dashboard documentation is maintained at:

`dashboard/README.md`
