-- ==============================================================
-- File    : queries/12_group_by.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : GROUP BY tests.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- All totals are unweighted survey SAMPLE values, not national estimates.
-- production_record = farmer-unit/crop grain; plot_crop = plot/crop grain. They are never joined together before summing.

-- G1. Sample harvest by crop (top 10)
SELECT c.crop_name, COUNT(*) AS farmer_crop_records, SUM(pr.total_crop_harvest_kg) AS sample_harvest_kg
FROM production_record pr JOIN crop c ON c.crop_id = pr.crop_id
GROUP BY c.crop_name ORDER BY sample_harvest_kg DESC NULLS LAST FETCH FIRST 10 ROWS ONLY;

-- G2. Records and harvest per season
SELECT s.agricultural_year, s.season_code, COUNT(*) AS farmer_crop_records, SUM(pr.total_crop_harvest_kg) AS sample_harvest_kg
FROM production_record pr JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id JOIN season s ON s.season_id = fu.season_id
GROUP BY s.agricultural_year, s.season_code ORDER BY 1, 2;

-- G3. Loss quantities by cause and stage (loss_record only; separate from the reported loss s2q39)
SELECT lt.loss_stage, lt.loss_label, COUNT(*) AS rows_reported, SUM(lr.quantity_kg) AS sample_loss_kg
FROM loss_record lr JOIN loss_type lt ON lt.loss_code = lr.loss_code
GROUP BY lt.loss_stage, lt.loss_label ORDER BY lt.loss_stage, sample_loss_kg DESC NULLS LAST;

-- G4. Utilization by use type with HAVING
SELECT ut.use_label, COUNT(*) AS rows_reported, SUM(u.quantity_kg) AS sample_kg
FROM utilization u JOIN use_type ut ON ut.use_code = u.use_code
GROUP BY ut.use_label HAVING COUNT(*) > 100 ORDER BY sample_kg DESC NULLS LAST;
