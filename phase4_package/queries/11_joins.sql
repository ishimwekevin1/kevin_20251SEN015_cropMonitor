-- ==============================================================
-- File    : queries/11_joins.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Join tests.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- All totals are unweighted survey SAMPLE values, not national estimates.
-- production_record = farmer-unit/crop grain; plot_crop = plot/crop grain. They are never joined together before summing.

-- J1. Five-table join: farmer-crop production with season, district and crop
SELECT s.agricultural_year, s.season_code, ga.district, c.crop_name, pr.total_crop_harvest_kg
FROM production_record pr
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
JOIN crop c ON c.crop_id = pr.crop_id
ORDER BY pr.total_crop_harvest_kg DESC NULLS LAST
FETCH FIRST 20 ROWS ONLY;

-- J2. Plot/crop grain: average plot harvest per crop (plot_crop -> plot -> crop, many-to-one only, no duplication)
SELECT c.crop_name, COUNT(*) AS plot_rows, ROUND(AVG(pc.plot_harvest_kg), 2) AS avg_plot_harvest_kg
FROM plot_crop pc JOIN plot p ON p.plot_id = pc.plot_id JOIN crop c ON c.crop_id = pc.crop_id
GROUP BY c.crop_name ORDER BY plot_rows DESC FETCH FIRST 10 ROWS ONLY;

-- J3. Outer join: crops and their category (crops without a category still appear)
SELECT c.crop_name, NVL(cc.category_name, '(no category)') AS category_name
FROM crop c LEFT JOIN crop_category cc ON cc.category_id = c.category_id
ORDER BY c.crop_name;

-- J4. Utilization with its use label for one production record
SELECT pr.production_id, ut.use_label, u.quantity_kg
FROM utilization u JOIN use_type ut ON ut.use_code = u.use_code JOIN production_record pr ON pr.production_id = u.production_id
WHERE pr.production_id = (SELECT MIN(production_id) FROM utilization);
