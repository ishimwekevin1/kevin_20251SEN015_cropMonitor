# Data Dictionary and Source-to-Target Crosswalk

**Project:** CropMonitor — Rwanda Seasonal Agricultural Survey 2024 Crop Production  
**Student:** ISHIMWE Kevin (20251SEN015)  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Scope:** Crop Production files for Seasons A, B and C

## Source metadata and schema differences

The official NISR microdata catalog lists the Season A, B and C Crop Production files as 95, 97 and 96 variables respectively. The CSV archive inspected for this project contained 96, 98 and 97 columns, respectively; the extra field is the CSV row identifier `id`. This crosswalk therefore covers the official questionnaire fields and the additional raw CSV `id` field. Season-specific metadata must be retained because some fields are not present in every season.

Official variable lists:
- Season A — https://microdata.statistics.gov.rw/index.php/catalog/113/datafile/F3
- Season B — https://microdata.statistics.gov.rw/index.php/catalog/113/datafile/F6
- Season C — https://microdata.statistics.gov.rw/index.php/catalog/113/datafile/F10
- Study documentation and questionnaires are linked from the same NISR catalog record.

## Mapping principles

1. The original row is preserved in `STG_CROP_PRODUCTION.raw_payload`; no source column is silently discarded.
2. The normalized target tables contain only fields required by the current CropMonitor scope.
3. All fields labelled **staging-only** remain available in the original JSON payload for later extension and audit.
4. Questionnaire skip logic means NULL/blank values are not automatically zero.
5. Coded values are not recoded until the corresponding NISR value labels are loaded and checked.
6. `Segment_ID` (IDQUEST) is retained as source traceability; `s1q4` is the segment/large-scale-farmer number and `s1q6` is the farmer/LSF identifier.

## Complete grouped source-field crosswalk

| Source field(s) | Meaning in NISR metadata | Target table / column | Treatment |
|---|---|---|---|
| `id` | CSV row identifier (present in inspected CSV) | `STG_CROP_PRODUCTION.source_row_number` plus raw payload | Staging/traceability only; do not treat as business key |
| `Segment_ID` | IDQUEST / segment survey identifier | `STG_CROP_PRODUCTION.raw_payload` | Preserve for source traceability |
| `s1q1` | Province | `GEOGRAPHIC_AREA.province` | Normalize with district |
| `s1q2` | District name and code | `GEOGRAPHIC_AREA.district` | Preserve original code/label in raw payload; normalized district label in target |
| `s1q3` | Stratum | `STRATUM.stratum_name` | Lookup |
| `s1q4` | Segment/LSF number | `FARM_UNIT.segment_id` | Part of farm-unit natural key |
| `s1q6` | Farmer/LSF ID | `FARM_UNIT.farmer_source_id` | Part of farm-unit natural key |
| `s1q7` | Farmer/LSF type | `FARM_TYPE.source_value` and `FARM_UNIT.farm_type_id` | Lookup |
| `s1q8` | Gender | `FARM_UNIT.gender` | Categorical value; retain source code/label |
| `s1q9` | Age | `FARM_UNIT.age_years` | Numeric validation; valid range 0–120 |
| `s1q14` | Whether farmer responded personally | Staging-only | Not in current analytical scope |
| `s1q17`, `s1q17_o` | Respondent relationship and other specification (Seasons B/C) | Staging-only | Preserve; not present in Season A metadata |
| `s2q1` | Plot number/ID | `PLOT.plot_number` | Natural key within farm unit |
| `s2q2` | Plot area in square metres | `PLOT.plot_area_m2` | Numeric validation; do not assume crop-specific area |
| `s2q3` | Number of main crops to be surveyed on plot | Staging-only | Preserve questionnaire context |
| `s2q4`, `s2q4_o` | Crop name and other crop specification | `CROP.crop_name` | Resolve controlled crop label; retain original text |
| `CropCategory` | Crop category | `CROP_CATEGORY.category_name`, `CROP.category_id` | Normalize lookup |
| `s2q5`, `s2q6` | Plant counts / plants to be harvested (Seasons A/B) | Staging-only | Absent from Season C metadata; retain raw |
| `s2q7` | Sowing date | Staging-only | Date parsing requires questionnaire format validation |
| `s2q8` | Expected harvest period | Staging-only | Categorical/period code; preserve source value |
| `s2q9`–`s2q12` | Improved seed use, source and seed type/current-season status | Staging-only | Seed-use extension outside current core model |
| `s2q10_o` | Other improved-seed source specification | Staging-only | Preserve free text |
| `s2q13_1`, `s2q13_2`, `s2q14`, `s2q15` | Traditional seed unit, quantity, purchased quantity and cost | Staging-only | Preserve unit and RWF cost; no current target columns |
| `s2q16_1`, `s2q16_2`, `s2q17`, `s2q18` | Improved seed unit, quantity, purchased quantity and cost | Staging-only | Preserve unit and RWF cost; no current target columns |
| `s2q19_1`, `s2q19_2`, `s2q19_3` | Harvest measurement unit, quantity in unit and quantity in kg | Staging-only | Retain as source detail; do not add to s2q21/s2q22 totals |
| `s2q20_1`, `s2q20_2` | Remaining harvest quantity in unit and kg | Staging-only | Preserve source units |
| `s2q21` | Total harvest for this season (kg) | `PLOT_CROP.plot_harvest_kg` | Plot-crop harvest fact |
| `s2q22` | Total harvest for this crop during current season (kg) | `PRODUCTION_RECORD.total_crop_harvest_kg` | Farmer-unit/crop fact; avoid summing after plot joins |
| `s2q23`, `s2q24_a`, `s2q24_b`, `s2q24_c` | Production comparison with previous year and reason fields | Staging-only | Preserve; requires full questionnaire codebook |
| `s2q25` | Total production transformed/to be transformed | Staging-only | Aggregate; do not add to its component quantities |
| `s2q25_1`, `s2q25_2`, `s2q25_3` | Transformed quantity used as food, drink and other way | `UTILIZATION` / `USE_TYPE` | Candidate utilization categories after code validation |
| `s2q26` | Quantity sold/to be sold (kg) | `UTILIZATION` / `USE_TYPE` | Sales use category |
| `s2q27`, `s2q28` | Market type and selling price per kg | Staging-only | Categorical market and RWF price |
| `s2q29` | Household consumption (kg) | `UTILIZATION` / `USE_TYPE` | Household-consumption category |
| `s2q30` | Quantity used as wage for hired labour | `UTILIZATION` / `USE_TYPE` | Labour-payment category |
| `s2q31` | Quantity used as farm rent | `UTILIZATION` / `USE_TYPE` | Farm-rent category |
| `s2q32` | Quantity offered as gift | `UTILIZATION` / `USE_TYPE` | Gift category |
| `s2q33` | Quantity exchanged | `UTILIZATION` / `USE_TYPE` | Exchange category |
| `s2q34` | Quantity used as seed | `UTILIZATION` / `USE_TYPE` | Seed-use category |
| `s2q35` | Quantity used as fodder | `UTILIZATION` / `USE_TYPE` | Fodder category |
| `s2q36` | Quantity stored | `UTILIZATION` / `USE_TYPE` | Storage category |
| `s2q37` | Storage facility | Staging-only | Categorical storage-facility detail |
| `s2q38` | Quantity stored in public storage | `UTILIZATION` / `USE_TYPE` | Public-storage category; keep distinct from total stored |
| `s2q39` | Reported quantity of crop lost | `PRODUCTION_RECORD.utilization_reported_loss_kg` | Separate reported-loss measure; not the sum of causes |
| `s2q40` | Quantity used in another way | `UTILIZATION` / `USE_TYPE` | Other-use category |
| `s2q41`–`s2q44` | Theft, pests/insects, birds/animals, fallen stalks | `LOSS_RECORD` / `LOSS_TYPE` | Pre-harvest cause group (PRE) |
| `s2q45`–`s2q50` | Harvesting, transport, storage, processing, packaging, sales losses | `LOSS_RECORD` / `LOSS_TYPE` | Post-harvest cause group (POST) |
| `s3q1`, `s3q3`, `s3q7`, `s3q9`, `s3q16`, `s3q17`, `s3q18`, `s3q19` | Organic/inorganic fertilizer, micronutrient and pesticide use | Staging-only | Agricultural-practices extension outside current scope |
| `s3q5` | Organic fertilizer sufficiency (Season C metadata) | Staging-only | Season-specific field |
| `s4q1`–`s4q4`, `s4q6`, `s4q8`, `s4q9`, `s4q10_1`, `s4q11_1`, `s4q12_1`, `s4q14`, `s4q15` | Erosion, anti-erosion, land consolidation, machinery and irrigation practices | Staging-only | Agricultural-practices extension outside current scope |
| `s5q12` | Interview date | Staging-only | Parse to DATE only after confirming source format |
| `plot_weight` | Plot-level survey weight | `PLOT.plot_weight` | Retain at plot grain; do not join to farmer-crop facts without a verified estimation method |

## Normalized entity grain and key dependencies

- `SEASON`: one row per season code and agricultural year.
- `GEOGRAPHIC_AREA`: one row per province/district combination.
- `FARM_UNIT`: one row per season, segment and farmer/LSF identifier.
- `PLOT`: one row per farm unit and plot identifier.
- `CROP_CATEGORY`: one row per controlled category.
- `CROP`: one row per controlled crop name and category.
- `PRODUCTION_RECORD`: one row per farm unit and crop; contains farmer-crop harvest and s2q39 reported loss.
- `PLOT_CROP`: one row per plot and crop; contains plot harvest.
- `UTILIZATION`: one row per production record and utilization code.
- `LOSS_RECORD`: one row per production record and loss-cause code.
- `IMPORT_BATCH`, `STG_CROP_PRODUCTION`, `IMPORT_REJECT`: preserve import provenance, raw rows and rejected-row reasons.

## Important implementation cautions

- The source metadata lists 95/97/96 questionnaire variables, while the inspected CSV files had 96/98/97 columns because the CSVs include an additional `id` field. Reconcile this difference before importing.
- `s2q21` and `s2q22` have different grains and meanings. Do not substitute one for the other.
- `s2q25` is a total transformed quantity; do not sum it together with `s2q25_1`–`s2q25_3`.
- `s2q36` is total storage and `s2q38` is public storage; do not add both as independent uses without checking overlap.
- `s2q39` is a separate reported-loss value. It may not equal the sum of `s2q41`–`s2q50`.
- Plot area and plot weight belong to plot grain. A plot containing multiple crops does not imply that its full area/weight can be attributed to every crop.
- The current schema intentionally leaves many seed, input, agricultural-practice and respondent fields in staging. Add normalized entities only if they are in the approved analytical scope.

## Data quality and conversion rules

- Preserve the exact raw value before parsing numeric/date values.
- Confirm questionnaire code labels and special values (including 9999) before recoding.
- Treat missing values as unknown/not applicable until skip logic is reviewed; never globally replace NULL with zero.
- Review negative and extreme quantities against source metadata; log invalid rows rather than silently deleting them.
- Convert kilograms and square metres only where the source explicitly identifies the unit.
- Do not present unweighted survey sample sums as national estimates.
