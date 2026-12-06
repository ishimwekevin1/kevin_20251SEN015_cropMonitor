-- ==============================================================
-- File    : queries/14_views.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Query every view and show the results.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- All totals are unweighted survey SAMPLE values, not national estimates.
-- production_record = farmer-unit/crop grain; plot_crop = plot/crop grain. They are never joined together before summing.

SELECT * FROM vw_production_detail FETCH FIRST 15 ROWS ONLY;
SELECT * FROM vw_district_season_summary ORDER BY farmer_crop_records DESC FETCH FIRST 15 ROWS ONLY;
SELECT * FROM vw_loss_entry FETCH FIRST 15 ROWS ONLY;
SELECT * FROM vw_crop_production_summary FETCH FIRST 15 ROWS ONLY;
SELECT * FROM vw_loss_stage_summary FETCH FIRST 15 ROWS ONLY;
SELECT view_name FROM user_views ORDER BY view_name;
