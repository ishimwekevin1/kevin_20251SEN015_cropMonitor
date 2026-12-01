-- CropMonitor grain-safe analytical queries
-- Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B
-- All seasonal comparisons include agricultural_year to avoid combining
-- Season A/B/C observations from different survey years.

-- 1. Farmer-crop harvest by year, season and crop.
SELECT s.agricultural_year, s.season_code, c.crop_name,
       COUNT(*) AS farmer_crop_records,
       SUM(pr.total_crop_harvest_kg) AS sample_crop_harvest_kg
FROM production_record pr
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN crop c ON c.crop_id = pr.crop_id
GROUP BY s.agricultural_year, s.season_code, c.crop_name
ORDER BY s.agricultural_year, s.season_code, c.crop_name;

-- 2. Plot harvest by province and district.
SELECT s.agricultural_year, s.season_code, ga.province, ga.district,
       SUM(pc.plot_harvest_kg) AS sample_plot_harvest_kg
FROM plot_crop pc
JOIN plot p ON p.plot_id = pc.plot_id
JOIN farm_unit fu ON fu.farm_unit_id = p.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
GROUP BY s.agricultural_year, s.season_code, ga.province, ga.district
ORDER BY s.agricultural_year, s.season_code, ga.province, ga.district;

-- 3. Harvest per reported plot area by crop and district.
-- This is a descriptive ratio, not an official yield estimator: the schema
-- does not yet contain crop-specific planted area or verified survey weights.
SELECT s.agricultural_year, s.season_code, c.crop_name, ga.district,
       SUM(pc.plot_harvest_kg) /
         NULLIF(SUM(p.plot_area_m2) / 10000, 0) AS harvest_kg_per_reported_ha
FROM plot_crop pc
JOIN plot p ON p.plot_id = pc.plot_id
JOIN farm_unit fu ON fu.farm_unit_id = p.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
JOIN geographic_area ga ON ga.area_id = fu.area_id
JOIN crop c ON c.crop_id = pc.crop_id
GROUP BY s.agricultural_year, s.season_code, c.crop_name, ga.district
ORDER BY s.agricultural_year, s.season_code, c.crop_name, ga.district;

-- 4. Utilization totals are at farmer-crop grain.
SELECT s.agricultural_year, s.season_code, ut.use_label,
       SUM(u.quantity_kg) AS sample_quantity_kg
FROM utilization u
JOIN use_type ut ON ut.use_code = u.use_code
JOIN production_record pr ON pr.production_id = u.production_id
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
GROUP BY s.agricultural_year, s.season_code, ut.use_label
ORDER BY s.agricultural_year, s.season_code, ut.use_label;

-- 5. Pre-harvest loss causes.
SELECT s.agricultural_year, s.season_code, lt.loss_label,
       SUM(lr.quantity_kg) AS sample_loss_kg
FROM loss_record lr
JOIN loss_type lt ON lt.loss_code = lr.loss_code
JOIN production_record pr ON pr.production_id = lr.production_id
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
WHERE lt.loss_stage = 'PRE'
GROUP BY s.agricultural_year, s.season_code, lt.loss_label
ORDER BY s.agricultural_year, s.season_code, lt.loss_label;

-- 6. Post-harvest loss causes.
SELECT s.agricultural_year, s.season_code, lt.loss_label,
       SUM(lr.quantity_kg) AS sample_loss_kg
FROM loss_record lr
JOIN loss_type lt ON lt.loss_code = lr.loss_code
JOIN production_record pr ON pr.production_id = lr.production_id
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
WHERE lt.loss_stage = 'POST'
GROUP BY s.agricultural_year, s.season_code, lt.loss_label
ORDER BY s.agricultural_year, s.season_code, lt.loss_label;

-- 7. Compare reported s2q39 loss with the sum of cause-level loss records.
-- The cause rows are aggregated before joining to avoid multiplication.
WITH cause_totals AS (
  SELECT production_id, SUM(quantity_kg) AS cause_loss_kg
  FROM loss_record
  GROUP BY production_id
)
SELECT s.agricultural_year, s.season_code,
       SUM(pr.utilization_reported_loss_kg) AS s2q39_reported_loss_kg,
       SUM(ct.cause_loss_kg) AS cause_breakdown_total_kg
FROM production_record pr
JOIN farm_unit fu ON fu.farm_unit_id = pr.farm_unit_id
JOIN season s ON s.season_id = fu.season_id
LEFT JOIN cause_totals ct ON ct.production_id = pr.production_id
GROUP BY s.agricultural_year, s.season_code
ORDER BY s.agricultural_year, s.season_code;

-- Weighting warning:
-- plot_weight is plot-level. Do not join plot weights to farmer-crop
-- utilization/loss totals. Validate NISR's weighting methodology first.
