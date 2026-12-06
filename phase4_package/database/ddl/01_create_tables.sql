-- ==============================================================
-- File    : database/ddl/01_create_tables.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Reference DDL: all 18 project tables (columns, NOT NULL, DEFAULT, PK, UNIQUE, CHECK), parents first.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- NOTE: my tables already exist and hold 76,863 loaded rows, so I did NOT re-run this file on the live schema.
-- It documents the final table design and rebuilds an empty copy. Foreign keys are added in 02_constraints.sql.
-- Tablespace: USERS (the only tablespace my FreeSQL user can see).

CREATE TABLE crop_category (
  category_id NUMBER,
  category_name VARCHAR2(100) CONSTRAINT nn_crop_category_category_name NOT NULL,
  CONSTRAINT pk_crop_category PRIMARY KEY (category_id),
  CONSTRAINT uq_crop_category_category_name UNIQUE (category_name)
) TABLESPACE USERS;

CREATE TABLE crop (
  crop_id NUMBER,
  crop_name VARCHAR2(150) CONSTRAINT nn_crop_crop_name NOT NULL,
  category_id NUMBER,
  CONSTRAINT pk_crop PRIMARY KEY (crop_id),
  CONSTRAINT uq_crop_crop_name UNIQUE (crop_name)
) TABLESPACE USERS;

CREATE TABLE farm_type (
  farm_type_id NUMBER,
  source_value VARCHAR2(100) CONSTRAINT nn_farm_type_source_value NOT NULL,
  CONSTRAINT pk_farm_type PRIMARY KEY (farm_type_id),
  CONSTRAINT uq_farm_type_source_value UNIQUE (source_value)
) TABLESPACE USERS;

CREATE TABLE stratum (
  stratum_id NUMBER,
  stratum_name VARCHAR2(150) CONSTRAINT nn_stratum_stratum_name NOT NULL,
  CONSTRAINT pk_stratum PRIMARY KEY (stratum_id),
  CONSTRAINT uq_stratum_stratum_name UNIQUE (stratum_name)
) TABLESPACE USERS;

CREATE TABLE geographic_area (
  area_id NUMBER,
  province VARCHAR2(100) CONSTRAINT nn_geographic_area_province NOT NULL,
  district VARCHAR2(100) CONSTRAINT nn_geographic_area_district NOT NULL,
  CONSTRAINT pk_geographic_area PRIMARY KEY (area_id),
  CONSTRAINT uq_geographic_area_province_district UNIQUE (province, district)
) TABLESPACE USERS;

CREATE TABLE season (
  season_id NUMBER,
  season_code CHAR(1) CONSTRAINT nn_season_season_code NOT NULL,
  agricultural_year VARCHAR2(20) CONSTRAINT nn_season_agricultural_year NOT NULL,
  source_filename VARCHAR2(255),
  CONSTRAINT pk_season PRIMARY KEY (season_id),
  CONSTRAINT uq_season_code_year UNIQUE (season_code, agricultural_year),
  CONSTRAINT ck_season_season_code CHECK (season_code IN ('A','B','C'))
) TABLESPACE USERS;

CREATE TABLE farm_unit (
  farm_unit_id NUMBER,
  season_id NUMBER CONSTRAINT nn_farm_unit_season_id NOT NULL,
  segment_id VARCHAR2(100) CONSTRAINT nn_farm_unit_segment_id NOT NULL,
  farmer_source_id VARCHAR2(100) CONSTRAINT nn_farm_unit_farmer_source_id NOT NULL,
  area_id NUMBER CONSTRAINT nn_farm_unit_area_id NOT NULL,
  stratum_id NUMBER,
  farm_type_id NUMBER,
  gender VARCHAR2(30),
  age_years NUMBER(3,0),
  CONSTRAINT pk_farm_unit PRIMARY KEY (farm_unit_id),
  CONSTRAINT uq_farm_unit_season_segment_farmer UNIQUE (season_id, segment_id, farmer_source_id),
  CONSTRAINT ck_farm_unit_age_years CHECK (age_years IS NULL OR age_years BETWEEN 0 AND 120)
) TABLESPACE USERS;

CREATE TABLE plot (
  plot_id NUMBER,
  farm_unit_id NUMBER CONSTRAINT nn_plot_farm_unit_id NOT NULL,
  plot_number VARCHAR2(50) CONSTRAINT nn_plot_plot_number NOT NULL,
  plot_area_m2 NUMBER(18,3),
  plot_weight NUMBER(18,8),
  CONSTRAINT pk_plot PRIMARY KEY (plot_id),
  CONSTRAINT uq_plot_farm_unit_plot_number UNIQUE (farm_unit_id, plot_number),
  CONSTRAINT ck_plot_plot_area_m2 CHECK (plot_area_m2 IS NULL OR plot_area_m2 >= 0),
  CONSTRAINT ck_plot_plot_weight CHECK (plot_weight IS NULL OR plot_weight >= 0)
) TABLESPACE USERS;

CREATE TABLE plot_crop (
  plot_crop_id NUMBER,
  plot_id NUMBER CONSTRAINT nn_plot_crop_plot_id NOT NULL,
  crop_id NUMBER CONSTRAINT nn_plot_crop_crop_id NOT NULL,
  plot_harvest_kg NUMBER(20,3),
  CONSTRAINT pk_plot_crop PRIMARY KEY (plot_crop_id),
  CONSTRAINT uq_plot_crop_plot_crop UNIQUE (plot_id, crop_id),
  CONSTRAINT ck_plot_crop_plot_harvest_kg CHECK (plot_harvest_kg IS NULL OR plot_harvest_kg >= 0)
) TABLESPACE USERS;

CREATE TABLE production_record (
  production_id NUMBER,
  farm_unit_id NUMBER CONSTRAINT nn_production_record_farm_unit_id NOT NULL,
  crop_id NUMBER CONSTRAINT nn_production_record_crop_id NOT NULL,
  total_crop_harvest_kg NUMBER(20,3),
  utilization_reported_loss_kg NUMBER(20,3),
  source_row_key VARCHAR2(200),
  CONSTRAINT pk_production_record PRIMARY KEY (production_id),
  CONSTRAINT uq_production_record_farm_unit_crop UNIQUE (farm_unit_id, crop_id),
  CONSTRAINT ck_production_record_total_crop_harvest_kg CHECK (total_crop_harvest_kg IS NULL OR total_crop_harvest_kg >= 0)
) TABLESPACE USERS;

CREATE TABLE use_type (
  use_code VARCHAR2(30),
  use_label VARCHAR2(120) CONSTRAINT nn_use_type_use_label NOT NULL,
  source_question VARCHAR2(30),
  CONSTRAINT pk_use_type PRIMARY KEY (use_code)
) TABLESPACE USERS;

CREATE TABLE utilization (
  production_id NUMBER,
  use_code VARCHAR2(30),
  quantity_kg NUMBER(20,3),
  CONSTRAINT pk_utilization PRIMARY KEY (production_id, use_code),
  CONSTRAINT ck_utilization_quantity_kg CHECK (quantity_kg IS NULL OR quantity_kg >= 0)
) TABLESPACE USERS;

CREATE TABLE loss_type (
  loss_code VARCHAR2(30),
  loss_label VARCHAR2(120) CONSTRAINT nn_loss_type_loss_label NOT NULL,
  source_question VARCHAR2(30) CONSTRAINT nn_loss_type_source_question NOT NULL,
  loss_stage VARCHAR2(12) CONSTRAINT nn_loss_type_loss_stage NOT NULL,
  CONSTRAINT pk_loss_type PRIMARY KEY (loss_code),
  CONSTRAINT ck_loss_type_loss_stage CHECK (loss_stage IN ('PRE','POST'))
) TABLESPACE USERS;

CREATE TABLE loss_record (
  production_id NUMBER,
  loss_code VARCHAR2(30),
  quantity_kg NUMBER(20,3),
  CONSTRAINT pk_loss_record PRIMARY KEY (production_id, loss_code),
  CONSTRAINT ck_loss_record_quantity_kg CHECK (quantity_kg IS NULL OR quantity_kg >= 0)
) TABLESPACE USERS;

CREATE TABLE loss_record_audit (
  audit_id NUMBER,
  production_id NUMBER,
  loss_code VARCHAR2(30),
  action_type VARCHAR2(10) CONSTRAINT nn_loss_record_audit_action_type NOT NULL,
  old_quantity_kg NUMBER(20,3),
  new_quantity_kg NUMBER(20,3),
  changed_at TIMESTAMP(6) DEFAULT SYSTIMESTAMP CONSTRAINT nn_loss_record_audit_changed_at NOT NULL,
  changed_by VARCHAR2(128) DEFAULT USER CONSTRAINT nn_loss_record_audit_changed_by NOT NULL,
  CONSTRAINT pk_loss_record_audit PRIMARY KEY (audit_id)
) TABLESPACE USERS;

CREATE TABLE import_batch (
  batch_id NUMBER,
  source_filename VARCHAR2(255) CONSTRAINT nn_import_batch_source_filename NOT NULL,
  season_code CHAR(1),
  started_at TIMESTAMP(6) DEFAULT SYSTIMESTAMP CONSTRAINT nn_import_batch_started_at NOT NULL,
  completed_at TIMESTAMP(6),
  rows_read NUMBER DEFAULT 0 CONSTRAINT nn_import_batch_rows_read NOT NULL,
  rows_loaded NUMBER DEFAULT 0 CONSTRAINT nn_import_batch_rows_loaded NOT NULL,
  rows_rejected NUMBER DEFAULT 0 CONSTRAINT nn_import_batch_rows_rejected NOT NULL,
  batch_status VARCHAR2(20) DEFAULT 'STARTED',
  CONSTRAINT pk_import_batch PRIMARY KEY (batch_id),
  CONSTRAINT ck_import_batch_season_code CHECK (season_code IN ('A','B','C')),
  CONSTRAINT ck_import_batch_rows CHECK (rows_read >= 0 AND rows_loaded >= 0 AND rows_rejected >= 0),
  CONSTRAINT ck_import_batch_dates CHECK (completed_at IS NULL OR completed_at >= started_at)
) TABLESPACE USERS;

CREATE TABLE import_reject (
  reject_id NUMBER,
  batch_id NUMBER CONSTRAINT nn_import_reject_batch_id NOT NULL,
  source_row_number NUMBER,
  reject_reason VARCHAR2(1000) CONSTRAINT nn_import_reject_reject_reason NOT NULL,
  raw_payload CLOB,
  rejected_at TIMESTAMP(6) DEFAULT SYSTIMESTAMP CONSTRAINT nn_import_reject_rejected_at NOT NULL,
  CONSTRAINT pk_import_reject PRIMARY KEY (reject_id)
) TABLESPACE USERS;

CREATE TABLE stg_crop_production (
  staging_id NUMBER,
  batch_id NUMBER CONSTRAINT nn_stg_crop_production_batch_id NOT NULL,
  season_code CHAR(1) CONSTRAINT nn_stg_crop_production_season_code NOT NULL,
  source_row_number NUMBER CONSTRAINT nn_stg_crop_production_source_row_number NOT NULL,
  raw_payload CLOB CONSTRAINT nn_stg_crop_production_raw_payload NOT NULL,
  staged_at TIMESTAMP(6) DEFAULT SYSTIMESTAMP CONSTRAINT nn_stg_crop_production_staged_at NOT NULL,
  processing_status VARCHAR2(20) DEFAULT 'PENDING',
  processing_message VARCHAR2(1000),
  CONSTRAINT pk_stg_crop_production PRIMARY KEY (staging_id),
  CONSTRAINT uq_stg_crop_production_row UNIQUE (batch_id, source_row_number),
  CONSTRAINT ck_stg_crop_production_season_code CHECK (season_code IN ('A','B','C')),
  CONSTRAINT ck_stg_crop_production_source_row_number CHECK (source_row_number > 0)
) TABLESPACE USERS;

