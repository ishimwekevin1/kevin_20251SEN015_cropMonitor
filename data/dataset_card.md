# Dataset Card — Rwanda Seasonal Agricultural Survey 2024: Crop Production

**Student:** ISHIMWE Kevin (20251SEN015)  
**Course:** INSY 8311 — Database Development with PL/SQL

## Source and reuse
- **Source:** National Institute of Statistics of Rwanda (NISR), Rwanda Seasonal Agricultural Survey 2024 (2023/2024 survey period).
- **Collection:** https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- **Dataset page:** https://data.gov.rw/datasets/f1fe0aa2-fbb5-4945-a4d7-796cd3703d00
- **Licence / terms:** NISR Data Sharing Platform terms and dataset-specific reuse conditions must be checked and acknowledged. The project notes CC BY 4.0 where applicable; confirm the specific dataset licence before redistribution.
- **Format:** CSV, three season-specific Crop Production files; accompanying metadata.csv files.
- **Collected / acquired:** Survey records refer to 2023/2024; archive retrieved for this project on 11 November 2026.
- **Record meaning:** A survey record in the crop-production table. The data includes farmer/segment context and crop-related plot and utilization/loss questionnaire fields. Field grain must be interpreted using the questionnaire and metadata.

## Inspected Crop Production file statistics
| Season | Records | Columns | Exact duplicate rows | Missing cells |
|---|---:|---:|---:|---:|
| A | 39,330 | 96 | 0 | 1,007,574 |
| B | 35,584 | 98 | 0 | 866,751 |
| C | 1,949 | 97 | 0 | 38,662 |
| **Total** | **76,863** | **Season-specific** | **0** | **1,912,987** |

These counts were computed directly from the three CSV files. Every row contains at least one missing cell because fields are conditional questionnaire fields; zero complete rows does not by itself indicate unusable data. Missingness must be interpreted by question/skip logic.

## Initial quality review (not yet cleaned)
- Exact duplicate-row count: zero in each Crop Production CSV.
- Row-level missingness: all rows have at least one missing cell; many fields are conditional or not applicable.
- Schemas differ by season (96, 98 and 97 columns). Season is recorded from source-file identity during staging.
- Identifier-like fields include `id` and `Segment_ID`; retain the source unchanged in restricted/raw storage and assess anonymization before public redistribution. No names or phone numbers were identified in the inspected Crop Production schema, but this is not a complete privacy review.
- Values such as `9999`, zero, and negative values must not be silently recoded or deleted. Confirm definitions against questionnaire documentation.
- Extreme numeric values require validation and source-context review.
- Crop-production records are survey observations, not a census. Do not describe unweighted totals as national estimates.

## Cleaning and traceability
Phase IV will preserve raw source files, use staging, record source row numbers and batches, validate conversions and references, and retain reject evidence. Type conversions, code normalization and handling of special values will be documented before cleaning.

## Files
The source archive includes other SAS tables and season files; this Phase II logical design initially focuses on the Crop Production dataset across Seasons A, B and C.