-- P9 GetCartonStatus / Validate_Batch_Cartons v2 schema & sys_config migration.
-- Adds the 7 new Seagate carton attributes + batch_validation_status to both
-- p9_carton_info and p9_carton_info_history in identical order so archive SELECT * stays aligned.

SET @schema_name = DATABASE();

-- 1. Add new columns to p9_carton_info.
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'control') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `control` varchar(255) DEFAULT NULL COMMENT ''Active controls for this PN (CONTROL)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'assypn') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `assypn` varchar(100) DEFAULT NULL COMMENT ''Bottom Cap PN (ASSYPN)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'assypnflag') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `assypnflag` varchar(16) DEFAULT NULL COMMENT ''Bottom cap required flag Y/N (ASSYPNFLAG)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'oba_state') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `oba_state` varchar(32) DEFAULT NULL COMMENT ''OBA status P/F/H (OBA_STATE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'c_state') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `c_state` varchar(32) DEFAULT NULL COMMENT ''Carton state P/F/N (C_STATE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'pkgtype') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `pkgtype` varchar(64) DEFAULT NULL COMMENT ''Package/Item type (PKGTYPE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'coo') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `coo` varchar(64) DEFAULT NULL COMMENT ''Shipping destination / COO (COO)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info' AND COLUMN_NAME = 'batch_validation_status') = 0,
    'ALTER TABLE `p9_carton_info` ADD COLUMN `batch_validation_status` varchar(32) DEFAULT NULL COMMENT ''Batch validation result: NULL-pending, PASSED, FAILED''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. Add the exact same columns in the exact same order to p9_carton_info_history (if it exists).
SET @p9_history_exists = (
    SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history'
);

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'control') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `control` varchar(255) DEFAULT NULL COMMENT ''Active controls for this PN (CONTROL)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'assypn') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `assypn` varchar(100) DEFAULT NULL COMMENT ''Bottom Cap PN (ASSYPN)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'assypnflag') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `assypnflag` varchar(16) DEFAULT NULL COMMENT ''Bottom cap required flag Y/N (ASSYPNFLAG)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'oba_state') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `oba_state` varchar(32) DEFAULT NULL COMMENT ''OBA status P/F/H (OBA_STATE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'c_state') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `c_state` varchar(32) DEFAULT NULL COMMENT ''Carton state P/F/N (C_STATE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'pkgtype') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `pkgtype` varchar(64) DEFAULT NULL COMMENT ''Package/Item type (PKGTYPE)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'coo') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `coo` varchar(64) DEFAULT NULL COMMENT ''Shipping destination / COO (COO)''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    @p9_history_exists > 0 AND (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'p9_carton_info_history' AND COLUMN_NAME = 'batch_validation_status') = 0,
    'ALTER TABLE `p9_carton_info_history` ADD COLUMN `batch_validation_status` varchar(32) DEFAULT NULL COMMENT ''Batch validation result: NULL-pending, PASSED, FAILED''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. Configure P9 Seagate API Station_Name and Operation in sys_config.
INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P9接口Station_Name',
    'p9.api.station-name',
    'ASR004',
    'Y',
    'admin',
    NOW(),
    'Station_Name sent to Seagate P9 GetCartonStatus and Validate_Batch_Cartons APIs'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p9.api.station-name'
);

INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P9接口Operation',
    'p9.api.operation',
    'DDSR',
    'Y',
    'admin',
    NOW(),
    'Operation sent to Seagate P9 GetCartonStatus and Validate_Batch_Cartons APIs'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p9.api.operation'
);
