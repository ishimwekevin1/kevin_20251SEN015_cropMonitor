# Logical ERD — CropMonitor

```mermaid
erDiagram
  SEASON ||--o{ FARM_UNIT : contains
  GEOGRAPHIC_AREA ||--o{ FARM_UNIT : locates
  STRATUM ||--o{ FARM_UNIT : classifies
  FARM_TYPE ||--o{ FARM_UNIT : classifies
  FARM_UNIT ||--o{ PLOT : owns
  FARM_UNIT ||--o{ PRODUCTION_RECORD : reports
  CROP_CATEGORY ||--o{ CROP : groups
  CROP ||--o{ PRODUCTION_RECORD : describes
  PLOT ||--o{ PLOT_CROP : contains
  CROP ||--o{ PLOT_CROP : planted_as
  PRODUCTION_RECORD ||--o{ UTILIZATION : allocates
  USE_TYPE ||--o{ UTILIZATION : defines
  PRODUCTION_RECORD ||--o{ LOSS_RECORD : reports
  LOSS_TYPE ||--o{ LOSS_RECORD : categorizes
  IMPORT_BATCH ||--o{ STG_CROP_PRODUCTION : stages
  IMPORT_BATCH ||--o{ IMPORT_REJECT : records
  IMPORT_BATCH ||--o{ STG_CROP_PRODUCTION : loads
```

Logical model is based on the existing schema. The separate grain of farmer-crop PRODUCTION_RECORD versus plot-crop PLOT_CROP is important to prevent duplicated farmer-crop loss/utilization totals. This Mermaid file is the editable source; the assignment still requires an exported PNG evidence file.