# Normalization — UNF to 3NF using inspected SAS 2024 records

**Project:** Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Student:** ISHIMWE Kevin (20251SEN015) | **Group:** B  
**Source:** NISR SAS 2024 Crop Production, Season C. The four observations below are the sample rows previously inspected for this project; they are not fabricated test data.

## What one source record represents

The wide Crop Production CSV stores one crop-production observation with farmer/segment and geographic context alongside crop, plot-harvest, farmer-crop harvest, utilization and loss questionnaire fields. The source schemas differ by season. The original source row must remain traceable, including fields outside the current analytical scope.

## UNF — original wide record

A single source row combines attributes from several logical entities. One inspected Season C row is represented below with selected fields only; all other original fields remain in the raw source payload.

| Province | District | Stratum | Segment | Farmer ID | Crop | Category | Plot harvest kg (s2q21) | Farmer-crop harvest kg (s2q22) | Reported loss (s2q39) |
|---|---|---|---:|---:|---|---|---:|---:|---:|
| Kigali | Nyarugenge | Agricultural land on hillside | 9 | 1 | Soybean | Soybean | 15 | 25 | 0 |

**Problem:** farmer context, crop lookup values, plot-level harvest and farmer-crop totals coexist in one wide row. Repeated farmer/crop and lookup values create update anomalies, while mixing plot and farmer-crop grains risks double counting.

## 1NF — atomic source observations

Keep one source observation per row and preserve each field as an atomic value. The inspected sample contains these four records:

| Province | District | Segment | Farmer ID | Crop | Plot harvest kg | Farmer-crop harvest kg | Reported loss |
|---|---|---:|---:|---|---:|---:|---:|
| Kigali | Nyarugenge | 9 | 1 | Soybean | 15 | 25 | 0 |
| Kigali | Nyarugenge | 9 | 1 | Bush bean | 49 | 49 | 1 |
| Kigali | Nyarugenge | 9 | 2 | Soybean | 49 | 85 | 1 |
| Kigali | Nyarugenge | 9 | 2 | Bush bean | 67 | 95 | 1 |

**Dependency removed:** the repeating crop observation is represented as an individual atomic row; farmer and geographic context is still repeated at this stage.

## 2NF — separate farm-unit, crop and farmer-crop facts

The source observation has multiple logical determinants. Split farm-level context from crop identity and farmer-crop measures.

**FARM_UNIT sample (natural key: season + segment + farmer ID):**

| Season | Province | District | Stratum | Segment | Farmer ID |
|---|---|---|---|---:|---:|
| C | Kigali | Nyarugenge | Agricultural land on hillside | 9 | 1 |
| C | Kigali | Nyarugenge | Agricultural land on hillside | 9 | 2 |

**CROP sample:**

| Crop name | Category |
|---|---|
| Soybean | Soybean |
| Bush bean | Bush bean |

**PRODUCTION_RECORD sample (farmer-unit/crop grain):**

| Season | Segment | Farmer ID | Crop | Total crop harvest kg | Reported loss |
|---|---:|---:|---|---:|---:|
| C | 9 | 1 | Soybean | 25 | 0 |
| C | 9 | 1 | Bush bean | 49 | 1 |
| C | 9 | 2 | Soybean | 85 | 1 |
| C | 9 | 2 | Bush bean | 95 | 1 |

The source excerpt also reports plot harvest values (15, 49, 49, 67 kg), but the selected excerpt does not include plot identifiers. Therefore, it does not provide enough information to construct a truthful keyed PLOT/PLOT_CROP sample table; the complete source row and plot identifier are retained for that mapping.

**Dependency removed:** attributes that depend only on the farm-unit key or crop key are separated from the farmer-unit/crop fact, removing partial dependencies and clarifying fact grain.

## 3NF — resolve transitive lookup dependencies

Move descriptive labels into their own lookup tables and reference them from fact/context tables.

**GEOGRAPHIC_AREA sample:**

| Province | District |
|---|---|
| Kigali | Nyarugenge |

**STRATUM sample:**

| Stratum name |
|---|
| Agricultural land on hillside |

**CROP_CATEGORY and CROP sample:**

| Category name | Crop name |
|---|---|
| Soybean | Soybean |
| Bush bean | Bush bean |

The logical schema also separates FARM_TYPE, USE_TYPE and LOSS_TYPE lookup values. Their full coded labels must be populated from the NISR questionnaire/codebook, not guessed from numeric or abbreviated source values.

**Dependency removed:** transitive descriptive dependencies (district on geographic area, crop on category, and codes on lookup labels) are moved to reference entities. Fact rows store foreign keys and measured values.

## Resulting logical entities

- SEASON, GEOGRAPHIC_AREA, STRATUM, FARM_TYPE
- CROP_CATEGORY, CROP, FARM_UNIT, PLOT
- PRODUCTION_RECORD, PLOT_CROP
- USE_TYPE, UTILIZATION, LOSS_TYPE, LOSS_RECORD
- IMPORT_BATCH, STG_CROP_PRODUCTION, IMPORT_REJECT

## Grain and integrity rules

- FARM_UNIT is unique within season by source segment and farmer ID.
- PLOT is unique within farm unit by plot identifier.
- PRODUCTION_RECORD is farmer-unit/crop grain.
- PLOT_CROP is plot/crop grain.
- UTILIZATION and LOSS_RECORD attach to PRODUCTION_RECORD so farmer-crop quantities are not multiplied by plot joins.
- The reported-loss measure s2q39 remains distinct from the s2q41–s2q50 cause breakdown.
- Plot area is not assumed to be crop-specific; a yield denominator must not sum the same plot area once per crop without validating the survey's area grain.
- Survey weights and official estimation methodology must be confirmed before making population-level estimates.

## Limitations and Phase IV cleaning checklist

1. Preserve the three season-specific schemas (96, 98 and 97 columns in the previously inspected exports); do not force missing season fields to zero.
2. Keep original rows and source row ordinals in staging for traceability.
3. Validate date formats, numeric conversions, code labels and units against NISR metadata before normalized loading.
4. Treat blanks as missing/not applicable until skip logic is understood.
5. Do not recode 9999, negative values or outliers without source documentation.
6. Keep identifier-like fields restricted and satisfy the assignment's anonymisation requirement before public redistribution.

The tables above demonstrate the dependency decomposition using real inspected values. Surrogate primary-key values are intentionally omitted from these examples because they are generated by Oracle and were not present in the source observations.
