# Dataset Card — Rwanda Seasonal Agricultural Survey 2024: Crop Production

**Student:** ISHIMWE Kevin (20251SEN015) | **Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL

## Source and reuse
- **Producer:** National Institute of Statistics of Rwanda (NISR).
- **Collection:** https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- **Dataset page:** https://data.gov.rw/datasets/f1fe0aa2-fbb5-4945-a4d7-796cd3703d00
- **Official microdata file pages:** Season A (F3), Season B (F6), Season C (F10) in NISR catalogue 113.
- **Licence / terms:** the Data Sharing Platform page for the collection permits reuse with attribution; check each file's current terms before redistribution. Cite NISR and do not imply endorsement.
- **Format:** CSV, season-specific Crop Production files; separate metadata and questionnaire/codebook materials.
- **Reference period:** agricultural year 2023/2024. Season A: September 2023–February 2024; Season B: March–June 2024; Season C: July–September 2024.
- **Acquisition note:** the three files were inspected for this project in November 2026. The public GitHub repository currently contains this card and a raw-folder README, not the raw CSV bytes.
- **Unit of observation:** a Crop Production survey record containing farmer/segment context and crop-related plot, harvest, utilization and loss questionnaire fields. The analytical grain differs by variable; plot-crop harvest must be distinguished from farmer-crop utilization/loss.

## Inspected Crop Production file statistics

| Season | Records | Columns in supplied CSV | Exact duplicate rows | Missing cells |
|---|---:|---:|---:|---:|
| A | 39,330 | 96 | 0 | 1,007,574 |
| B | 35,584 | 98 | 0 | 866,751 |
| C | 1,949 | 97 | 0 | 38,662 |
| **Total** | **76,863** | Season-specific | **0** | **1,912,987** |

The official microdata catalogue reports 95, 97 and 96 questionnaire variables respectively; the supplied CSV exports contain one additional row identifier field. Reconcile against the exact source file version retained for the submission.

These statistics were recorded from the earlier direct inspection of the three CSV files. Reconfirm them against the exact original files used for the final demonstration. Each row contains at least one missing cell; this is expected in part because of conditional questionnaire questions and skip patterns. Missing cells are not automatically errors.

## Initial quality review (not yet cleaned)

- Exact duplicate-row count: zero in each inspected Crop Production CSV.
- Missing cells: 1,912,987 in total across the three files; all rows contain at least one missing cell.
- Schema differences: A/B/C exports have 96/98/97 columns, so season identity and source filename must be preserved.
- Identifier-like fields include `id`, `Segment_ID`, segment number and farmer identifier. These require privacy review and restricted handling before public redistribution.
- The inspected Crop Production schema did not show respondent names or phone numbers; this is not a complete privacy review of all survey files.
- Values such as 9999, zero and negative values must not be silently recoded or deleted. Confirm their meaning against the questionnaire and codebook.
- Numeric outliers and coded categorical values require source-context review before cleaning.
- Survey observations are not a census. Do not present unweighted sample sums as national estimates.

## Cleaning and traceability plan

1. Preserve immutable source CSVs in restricted `data/raw/` storage; do not edit originals.
2. Create a separately documented anonymised/working copy if needed for public sharing or classroom demonstration.
3. Retain source filename, season and source record ordinal in staging.
4. Validate data types, code labels, units, missingness and skip logic against the NISR metadata before populating normalized fact tables.
5. Retain rejected source rows and reasons; record accepted/rejected counts per import batch.

## Scope

This Phase II design focuses on Crop Production across Seasons A, B and C. The NISR collection contains 12 datasets in total; other survey tables are outside the current normalized schema scope.
