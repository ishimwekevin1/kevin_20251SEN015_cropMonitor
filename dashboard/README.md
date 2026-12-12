# CropMonitor Streamlit Dashboard

## Overview

The CropMonitor dashboard connects directly to the student's Oracle AI Database 26ai schema and queries live analytical views. It uses real database records, not hard-coded or mock survey data.

## Technology

- Python 3.9.6
- Streamlit 1.50.0
- pandas 2.3.3
- python-oracledb 3.4.2
- Oracle AI Database 26ai

## Database views

The application queries:

- `VW_CROP_PRODUCTION_SUMMARY`
- `VW_LOSS_STAGE_SUMMARY`

## Setup

### 1. Install dependencies

From the repository root:

```bash
python3 -m pip install streamlit pandas oracledb
```

### 2. Configure Oracle connection

Set the following environment variables in the terminal. Do not put credentials in source control.

- `CROPMON_USER`
- `CROPMON_PASSWORD`
- `CROPMON_DSN`

For Oracle wallet connections, configure `TNS_ADMIN` and, when required, `ORACLE_WALLET_PASSWORD`.

### 3. Start the application

From the repository root:

```bash
python3 -m streamlit run dashboard/app.py
```

Open the dashboard at:

http://localhost:8501

## Dashboard functionality

- Oracle connection status.
- Agricultural year, season, province and district filters.
- Crop filter for production analysis.
- Production KPIs and harvest charts.
- Harvest summaries by crop and district.
- Reported loss analysis by stage and cause.
- Filtered production records.

## Interpretation and limitations

All totals are unweighted sample summaries and must not be presented as national estimates.

The farmer-crop and plot-crop grains must remain separate to avoid double counting.

Loss analysis uses loss stage, cause and geography. Crop filtering applies only to production because the current loss view does not include crop.

The dashboard requires accessible Oracle analytical views and valid database credentials.

## Security

Database credentials must remain outside source control. Database-side PL/SQL rules and triggers remain responsible for enforcing business rules.

## Project identity

- Project: CropMonitor — Rwanda Crop Production and Post-Harvest Loss Monitoring System
- Student: ISHIMWE Kevin
- Student ID: 20251SEN015
- Group: B
- Course: INSY 8311 — Database Development with PL/SQL