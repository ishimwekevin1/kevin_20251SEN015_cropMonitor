# Normalization — UNF to 3NF

**Project:** Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Student:** ISHIMWE Kevin (20251SEN015)  
**Source:** NISR SAS 2024 Crop Production (Season C records shown as an illustrative inspected sample)

## Grain and repeating groups
A source crop-production row contains farmer/segment and geographic context plus crop-specific survey responses and fields for plot harvest, utilization, loss, and related questions. Across records, a farmer/farm unit may report multiple crops and may have multiple plots. Farmer-crop utilization/loss responses must not be multiplied by the number of plots.

## UNF (Unnormalized form)
The original wide survey record is retained as-is. It mixes context (province, district, stratum, segment and farmer ID), crop information, plot measures, utilization/loss responses and other questionnaire fields in one wide record. Where multiple crop responses are represented across records, crop-specific information is embedded alongside context.

## 1NF
Represent individual fields as atomic values and retain one source row per crop-production observation. Repeated observations for different crops are separate records. Example sample rows from the inspected Season C CSV (selected columns; not a cleaned dataset):

| Province | District | Stratum | Segment | Farmer ID | Crop | Category | Plot harvest (s2q21) | Farmer-crop harvest (s2q22) | Reported loss (s2q39) |
|---|---|---|---|---|---|---|---:|---:|---:|
| Kigali | Nyarugenge | Agricultural land on hillside | 9 | 1 | Soybean | Soybean | 15 | 25 | 0 |
| Kigali | Nyarugenge | Agricultural land on hillside | 9 | 1 | Bush bean | Bush bean | 49 | 49 | 1 |
| Kigali | Nyarugenge | Agricultural land on hillside | 9 | 2 | Soybean | Soybean | 49 | 85 | 1 |
| Kigali | Nyarugenge | Agricultural land on hillside | 9 | 2 | Bush bean | Bush bean | 67 | 95 | 1 |

**Dependency removed:** the repeating crop observation is made into an individual record with atomic fields; context remains repeated at this stage.

## 2NF
Separate attributes that depend on the farm-unit key from attributes that depend on the crop/plot observation. Farm-unit context (season, segment, farmer ID, geography, stratum, farm type and demographic attributes) belongs to FARM_UNIT. Crop identity/classification belongs to CROP/CROP_CATEGORY. Plot context belongs to PLOT. Plot harvest belongs to PLOT_CROP; farmer-crop harvest and reported loss belong to PRODUCTION_RECORD. Utilization and loss breakdowns become child records.

**Dependency removed:** partial dependencies on only the farm-unit, crop, or plot component of composite observation keys are separated into their respective tables.

## 3NF
Resolve transitive dependencies into lookup/reference entities: province/district into GEOGRAPHIC_AREA; crop category into CROP_CATEGORY; crop into CROP; stratum and farm type into their lookup tables; utilization labels into USE_TYPE; loss cause and stage into LOSS_TYPE. Keep numeric facts in their fact tables.

**Dependency removed:** transitive lookup dependencies (e.g., crop category determined by crop, district/province hierarchy, and labels determined by codes) are separated from the observations.

## Proposed 3NF entities
- SEASON (season code + agricultural year)
- GEOGRAPHIC_AREA (province + district)
- STRATUM
- FARM_TYPE
- CROP_CATEGORY and CROP
- FARM_UNIT
- PLOT
- PRODUCTION_RECORD (farm-unit/crop grain)
- PLOT_CROP (plot/crop grain)
- USE_TYPE and UTILIZATION
- LOSS_TYPE and LOSS_RECORD
- IMPORT_BATCH, STG_CROP_PRODUCTION and IMPORT_REJECT

## Grain integrity
- FARM_UNIT is unique within season by segment and source farmer ID.
- PLOT is unique within farm unit by plot identifier.
- PRODUCTION_RECORD is farmer-unit/crop grain.
- PLOT_CROP is plot/crop grain.
- UTILIZATION and LOSS_RECORD attach to PRODUCTION_RECORD.
- The reported-loss measure s2q39 remains distinct from cause fields s2q41–s2q50.
- Weighting must be confirmed before making national estimates.

## Limitations
This normalization document is a logical demonstration based on inspected records and the dataset metadata/questionnaire. Final field-by-field mapping and datatype cleaning will be finalized against the exact source metadata and Phase IV implementation.