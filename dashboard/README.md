# CropMonitor Streamlit dashboard

The app in `app.py` connects directly to the student's Oracle schema and queries `VW_CROP_PRODUCTION_SUMMARY` and `VW_LOSS_STAGE_SUMMARY`. It uses live database views, not hard-coded or mock survey data.

## Setup

1. From the repository root, install the dependencies: `python -m pip install -r scripts/requirements.txt`.
2. Set environment variables in the shell (do not put credentials in source control):
   - `CROPMON_USER`
   - `CROPMON_PASSWORD`
   - `CROPMON_DSN`
   - If using an Oracle wallet: `TNS_ADMIN` and, when required, `ORACLE_WALLET_PASSWORD`.
3. Start the app: `streamlit run app.py`.

The app reports an empty state until normalized records exist in the source tables. The current staging validator does not populate those tables. Loss analysis uses loss stage, cause and geography; crop filtering applies only to production because the current loss view does not include crop.

## Interpretation

All totals are unweighted sample summaries. They must not be presented as national estimates. The current schema's farmer-crop and plot-crop grains must remain separate to avoid double counting.
