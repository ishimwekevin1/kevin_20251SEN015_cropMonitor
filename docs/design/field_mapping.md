# Raw field → destination mapping (CropMonitor)

Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B | INSY 8311
Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
Source: NISR Seasonal Agricultural Survey 2024, `Crop_Production` files for Seasons A, B, C.
Implemented in `scripts/load_crop_production.py` (the mapping below is what that script does).

Grain of the raw file: one row = one plot × one crop (verified: no duplicate
season + segment + farmer + plot + crop key).

## Identification and farm unit

| Raw field | Meaning | Destination | Rule |
|---|---|---|---|
| `Segment_ID` | Sampled segment | `FARM_UNIT.SEGMENT_ID` | integer → text |
| `s1q6` | Farmer/household number | `FARM_UNIT.FARMER_SOURCE_ID` | integer → text; with season + segment = unique farm unit |
| (file) | Season A / B / C | `SEASON.SEASON_CODE`; `FARM_UNIT.SEASON_ID` | year `2023/2024` |
| `s1q1` | Province | `GEOGRAPHIC_AREA.PROVINCE` | trimmed |
| `s1q2` | District | `GEOGRAPHIC_AREA.DISTRICT`; `FARM_UNIT.AREA_ID` | trimmed |
| `s1q3` | Stratum | `STRATUM.STRATUM_NAME`; `FARM_UNIT.STRATUM_ID` | trimmed |
| `s1q7` | Farm type | `FARM_TYPE.SOURCE_VALUE`; `FARM_UNIT.FARM_TYPE_ID` | trimmed, source wording kept |
| `s1q8` | Gender | `FARM_UNIT.GENDER` | missing stays NULL |
| `s1q9` | Age | `FARM_UNIT.AGE_YEARS` | outside 0–120 → NULL + logged |
| `id` | Source row id | `PRODUCTION_RECORD.SOURCE_ROW_KEY`, `IMPORT_REJECT.SOURCE_ROW_NUMBER` | traceability |

## Plot and crop

| Raw field | Destination | Rule |
|---|---|---|
| `s2q1` | `PLOT.PLOT_NUMBER` | with farm unit = unique plot |
| `s2q2` | `PLOT.PLOT_AREA_M2` | negative → NULL + logged |
| `plot_weight` | `PLOT.PLOT_WEIGHT` | survey weight, 8 decimals |
| `s2q4` | `CROP.CROP_NAME`; `PLOT_CROP.CROP_ID`; `PRODUCTION_RECORD.CROP_ID` | trimmed |
| `CropCategory` | `CROP_CATEGORY.CATEGORY_NAME`; `CROP.CATEGORY_ID` | each crop maps to exactly one category (verified) |
| `s2q21` | `PLOT_CROP.PLOT_HARVEST_KG` | plot-level harvest (kg) |

## Farmer-crop level (repeats across plot rows → one `PRODUCTION_RECORD`)

| Raw field | Destination | Rule |
|---|---|---|
| `s2q22` | `PRODUCTION_RECORD.TOTAL_CROP_HARVEST_KG` | first non-null across the plot rows |
| `s2q39` | `PRODUCTION_RECORD.UTILIZATION_REPORTED_LOSS_KG` | reported loss total, kept apart from the cause breakdown |

## Utilization (`UTILIZATION`, `USE_TYPE`) – only quantities > 0 are stored

| Raw | USE_CODE | Raw | USE_CODE |
|---|---|---|---|
| `s2q25` | TRANSFORMED | `s2q32` | GIFT |
| `s2q26` | SOLD | `s2q33` | EXCHANGE |
| `s2q29` | HOUSEHOLD | `s2q34` | SEED |
| `s2q30` | WAGE | `s2q35` | FODDER |
| `s2q31` | RENT | `s2q36` | STORED |
| `s2q40` | OTHER | | |

## Losses (`LOSS_RECORD`, `LOSS_TYPE`) – only quantities > 0 are stored

Stage follows the questionnaire: 2.41–2.44 pre-harvest, 2.45–2.50 post-harvest.

| Raw | LOSS_CODE | Stage | Raw | LOSS_CODE | Stage |
|---|---|---|---|---|---|
| `s2q41` | THEFT | PRE | `s2q46` | TRANSPORT | POST |
| `s2q42` | PEST | PRE | `s2q47` | STORAGE | POST |
| `s2q43` | ANIMAL | PRE | `s2q48` | PROCESSING | POST |
| `s2q44` | FALLEN | PRE | `s2q49` | PACKAGING | POST |
| `s2q45` | HARVEST | POST | `s2q50` | SALES | POST |

## Not loaded (documented decision)

All other columns (about 60 in Season A, e.g. detail sub-questions, `s2q38` stored in public storage,
`s2q25_*` splits, "other, specify" text, `s1q17`/`s3q5` season-specific fields) are **not** mapped in this
version. `s2q38` is a subset of `s2q36` and would double count if added to `UTILIZATION`.

## Data-handling rules applied

- Missing values stay NULL (no replacement by zero). 375 of 5,109 loaded plot-crop rows have no harvest value.
- No recoding of unusual values. Negative quantities (256 rows in the full data, all in `s2q47`) violate the
  schema's non-negative checks, so only that value is set to NULL and the original is logged in `IMPORT_REJECT`
  (`DATA_QUALITY`); the row is kept.
- Conflicting values across plot rows of one farmer-crop: first non-null kept, conflict logged (`DATA_CONFLICT`).
- Zero quantities are not stored in `UTILIZATION`/`LOSS_RECORD` (absence = nothing reported in that category).

## What was actually loaded into FreeSQL (verified by `sql/11_validate_load.sql`)

FreeSQL schema quota is 10 MB, the full data needs about 37 MB. A reproducible sample of **5,109 of 76,863** source
rows (whole farm units, stratified by season and district, seed 2024) was loaded: 2,022 farm units, 2,421 plots,
5,109 plot-crops, 4,791 production records, 11,760 utilization rows, 1,513 loss rows. The full dataset remains in the
local raw files and loads with `--full` on an instance with enough space.
