-- ==============================================================
-- File    : database/ddl/04_views.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Reporting, summary and protected views.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- Already existing views from Phase II/III: vw_crop_production_summary, vw_loss_stage_summary (kept as they are).

-- 1. Reporting view: joins six tables into one readable farmer-crop production result.
--    WITH READ ONLY: it is for reporting only, nobody should edit survey data through it.
CREATE OR REPLACE VIEW vw_production_detail AS
SELECT pr.production_id, s.agricultural_year, s.season_code, ga.province, ga.district,
       fu.farmer_source_id, c.crop_name, cc.category_name,
       pr.total_crop_harvest_kg, pr.utilization_reported_loss_kg
FROM production_record pr
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
JOIN crop c ON c.crop_id = pr.crop_id
LEFT JOIN crop_category cc ON cc.category_id = c.category_id
WITH READ ONLY;

-- 2. Summary view (GROUP BY): sample totals per year, season and district.
--    Counts and sums are unweighted survey SAMPLE values, not national estimates.
CREATE OR REPLACE VIEW vw_district_season_summary AS
SELECT agricultural_year, season_code, province, district,
       COUNT(*) AS farmer_crop_records,
       SUM(total_crop_harvest_kg) AS sample_harvest_kg,
       SUM(utilization_reported_loss_kg) AS sample_reported_loss_kg
FROM vw_production_detail
GROUP BY agricultural_year, season_code, province, district
WITH READ ONLY;

-- 3. Protected data-entry view: WITH CHECK OPTION means a loss quantity entered through it must be greater than 0,
--    because a row inserted or updated through the view has to stay visible to the view. I used CHECK OPTION here (and READ ONLY
--    on the reporting views) because this is the one view meant to accept changes, but only valid ones.
CREATE OR REPLACE VIEW vw_loss_entry AS
SELECT production_id, loss_code, quantity_kg
FROM loss_record
WHERE quantity_kg > 0
WITH CHECK OPTION CONSTRAINT ck_vw_loss_entry_quantity_kg;
