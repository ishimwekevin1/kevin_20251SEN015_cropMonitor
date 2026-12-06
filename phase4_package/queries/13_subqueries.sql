-- ==============================================================
-- File    : queries/13_subqueries.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Subquery tests.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- All totals are unweighted survey SAMPLE values, not national estimates.
-- production_record = farmer-unit/crop grain; plot_crop = plot/crop grain. They are never joined together before summing.

-- S1. Crops whose sample harvest is above the average crop total (subquery in HAVING)
SELECT c.crop_name, SUM(pr.total_crop_harvest_kg) AS sample_harvest_kg
FROM production_record pr JOIN crop c ON c.crop_id = pr.crop_id
GROUP BY c.crop_name
HAVING SUM(pr.total_crop_harvest_kg) > (SELECT AVG(t.total_kg) FROM (SELECT SUM(total_crop_harvest_kg) AS total_kg FROM production_record GROUP BY crop_id) t)
ORDER BY sample_harvest_kg DESC;

-- S2. Correlated EXISTS: crops that have at least one loss-cause record
SELECT c.crop_name FROM crop c
WHERE EXISTS (SELECT 1 FROM production_record pr JOIN loss_record lr ON lr.production_id = pr.production_id WHERE pr.crop_id = c.crop_id)
ORDER BY c.crop_name;

-- S3. IN subquery: districts that appear in more than one season
SELECT district FROM geographic_area
WHERE area_id IN (SELECT area_id FROM farm_unit GROUP BY area_id HAVING COUNT(DISTINCT season_id) > 1)
ORDER BY district FETCH FIRST 20 ROWS ONLY;

-- S4. Scalar subquery: each crop's share of all farmer-crop records
SELECT c.crop_name, COUNT(*) AS records,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM production_record), 2) AS pct_of_records
FROM production_record pr JOIN crop c ON c.crop_id = pr.crop_id
GROUP BY c.crop_name ORDER BY records DESC FETCH FIRST 10 ROWS ONLY;
