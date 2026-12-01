-- CropMonitor reusable analytical views
-- Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B

CREATE OR REPLACE VIEW vw_crop_production_summary AS
SELECT s.agricultural_year, s.season_code,
       ga.province, ga.district, c.crop_name,
       COUNT(*) AS farmer_crop_records,
       SUM(pr.total_crop_harvest_kg) AS sample_harvest_kg
FROM production_record pr
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
JOIN crop c ON c.crop_id = pr.crop_id
GROUP BY s.agricultural_year, s.season_code,
         ga.province, ga.district, c.crop_name;

CREATE OR REPLACE VIEW vw_loss_stage_summary AS
SELECT s.agricultural_year, s.season_code,
       ga.province, ga.district, lt.loss_stage,
       lt.loss_code, lt.loss_label,
       COUNT(*) AS loss_observations,
       SUM(lr.quantity_kg) AS sample_loss_kg
FROM loss_record lr
JOIN loss_type lt ON lt.loss_code = lr.loss_code
JOIN production_record pr ON pr.production_id = lr.production_id
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
GROUP BY s.agricultural_year, s.season_code,
         ga.province, ga.district, lt.loss_stage,
         lt.loss_code, lt.loss_label;

SELECT view_name FROM user_views
WHERE view_name IN ('VW_CROP_PRODUCTION_SUMMARY', 'VW_LOSS_STAGE_SUMMARY')
ORDER BY view_name;
