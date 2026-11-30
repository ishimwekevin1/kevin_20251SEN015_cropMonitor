# Data Dictionary and Raw-field Mapping (Working)

**Project:** CropMonitor — SAS 2024 Crop Production  
**Student:** ISHIMWE Kevin (20251SEN015)

This is a working mapping of the inspected source fields to the proposed 3NF design. Questionnaire codes are retained as source names. Season-specific schemas differ, and each season's metadata file must be used when interpreting fields. Raw data is preserved in staging/source files rather than discarded.

## Mapping rules
| Source field/group | Target table / columns | Notes / conversion |
|---|---|---|
| `id` | staging source-row key / source-row trace | Preserve for source traceability; do not use as globally unique farm-unit key without checking. |
| `Segment_ID` | FARM_UNIT.segment_id | Source segment identifier; store as text if source formatting requires. |
| `s1q1`, `s1q2` | GEOGRAPHIC_AREA.province, district | Normalize geography; source district may contain label/code combinations. |
| `s1q3` | STRATUM.stratum_name | Lookup. |
| `s1q4`, `s1q6`, season filename | FARM_UNIT.segment_id, farmer_source_id; SEASON | Farmer ID is scoped to season/segment; season derived from filename. |
| `s1q7` | FARM_TYPE.source_value | Lookup value. |
| `s1q8`, `s1q9`, season-specific household fields | FARM_UNIT.gender, age_years / review | Store only fields in scope; categorical/string values require validation. |
| `s2q4`, `CropCategory`, crop name/other fields | CROP and CROP_CATEGORY | Resolve source crop name and category consistently; retain original labels in staging. |
| plot identifier/plot context questionnaire fields | PLOT | Map after verifying the field definitions for each season in metadata/questionnaire. |
| `s2q21` | PLOT_CROP.plot_harvest_kg | Source unit and conversion to kg must be verified from metadata. |
| `s2q22` | PRODUCTION_RECORD.total_crop_harvest_kg | Farmer-crop reported total; verify units and special codes. |
| `s2q39` | PRODUCTION_RECORD.utilization_reported_loss_kg | Keep distinct from cause breakdown; verify units and special values. |
| `s2q41`–`s2q44` | LOSS_RECORD with LOSS_TYPE stage PRE | Cause breakdown; code/label definitions from questionnaire. |
| `s2q45`–`s2q50` | LOSS_RECORD with LOSS_TYPE stage POST | Cause breakdown; code/label definitions from questionnaire. |
| utilization questionnaire fields (`s2q25` onward and relevant responses) | UTILIZATION and USE_TYPE | Exact mapping of each coded use and quantity requires metadata/questionnaire crosswalk. |
| `plot_weight` | PLOT.plot_weight | Plot-level weight; do not join to farmer-crop utilization/loss totals without validating survey weighting method. |
| date fields such as `s5q12` | staging; date target only after validation | Validate format, then convert to DATE. |
| other questionnaire columns | staging; target only if in project scope | Do not drop without documenting scope and rationale. |

## Data-type and cleaning checklist (Phase IV)
- [ ] Confirm each field's meaning and type from season-specific metadata and questionnaire.
- [ ] Parse numeric values with validation; preserve original raw text.
- [ ] Confirm special values (including 9999) before NULL/recode decisions.
- [ ] Review negative loss values and extreme quantities; retain reject/audit evidence rather than silently deleting.
- [ ] Validate date format(s) before conversion to Oracle DATE.
- [ ] Normalize crop/category labels using a controlled lookup, retaining source labels.
- [ ] Confirm how season and agricultural year are assigned from source-file names.
- [ ] Avoid combining season codes across agricultural years.
- [ ] Confirm survey weight methodology before reporting weighted estimates.

## Remaining detailed crosswalk
A full question-by-question mapping of all season-specific fields requires matching the 96/98/97-column schemas to their metadata rows and questionnaire skip logic. This document is a working map, not a claim that all source fields have been finalized.