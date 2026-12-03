-- Persist PWAIN retry state for newly reported pallet-split carton codes.
-- Existing split records remain pwain_required=0 and are not sent retroactively.

SET @schema_name = DATABASE();

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND COLUMN_NAME = 'pwain_required') = 0,
    'ALTER TABLE pallet_split ADD COLUMN pwain_required tinyint NOT NULL DEFAULT 0 COMMENT ''Whether PWAIN transfer is required'' AFTER split_flag',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND COLUMN_NAME = 'pwain_status') = 0,
    'ALTER TABLE pallet_split ADD COLUMN pwain_status varchar(20) DEFAULT NULL COMMENT ''PENDING, RETRY_WAIT, SUCCESS or FAILED'' AFTER pwain_required',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND COLUMN_NAME = 'pwain_attempt_count') = 0,
    'ALTER TABLE pallet_split ADD COLUMN pwain_attempt_count int NOT NULL DEFAULT 0 COMMENT ''PWAIN calls already attempted'' AFTER pwain_status',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND COLUMN_NAME = 'pwain_success_time') = 0,
    'ALTER TABLE pallet_split ADD COLUMN pwain_success_time datetime DEFAULT NULL COMMENT ''PWAIN success time'' AFTER pwain_attempt_count',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND COLUMN_NAME = 'pwain_last_error') = 0,
    'ALTER TABLE pallet_split ADD COLUMN pwain_last_error varchar(1000) DEFAULT NULL COMMENT ''Last PWAIN failure reason'' AFTER pwain_success_time',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'pallet_split'
       AND INDEX_NAME = 'idx_pallet_split_pwain_retry') = 0,
    'ALTER TABLE pallet_split ADD INDEX idx_pallet_split_pwain_retry (pwain_required, pwain_status, pwain_attempt_count)',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

INSERT INTO sys_job
    (job_name, job_group, invoke_target, cron_expression, misfire_policy, concurrent, status,
     create_by, create_time, update_by, update_time, remark)
SELECT
    'PWAIN拆托箱码重试', 'DEFAULT', 'PwainRetryTask.retryPendingTransfers',
    '0/5 * * * * ?', '3', '1', '0',
    'admin', NOW(), 'admin', NOW(), '每5秒处理拆分表中的PWAIN待处理箱码；单箱最多尝试3次'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM sys_job WHERE invoke_target = 'PwainRetryTask.retryPendingTransfers'
);
