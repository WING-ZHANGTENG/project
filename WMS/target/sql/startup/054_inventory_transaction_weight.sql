-- Add weight and weight_status columns to inventory_transaction for P1 material weight tracking
-- and P1 finished-goods outbound weight reporting, plus configurable weight unit in sys_config.
-- Idempotent startup migration.

SET @schema_name = DATABASE();

-- 1. Add weight column.
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'inventory_transaction' AND COLUMN_NAME = 'weight') = 0,
    'ALTER TABLE `inventory_transaction` ADD COLUMN `weight` decimal(12,2) DEFAULT NULL COMMENT ''Weight''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. Add weight_status column (0-Not Required, 1-Pending, 2-Bound, 3-Missing).
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'inventory_transaction' AND COLUMN_NAME = 'weight_status') = 0,
    'ALTER TABLE `inventory_transaction` ADD COLUMN `weight_status` tinyint(1) DEFAULT 0 COMMENT ''Weight bind status: 0-Not Required, 1-Pending, 2-Bound, 3-Missing''',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. Add composite index for fast pending-weight outbound lookup.
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'inventory_transaction' AND INDEX_NAME = 'idx_inv_tx_weight_pending') = 0,
    'ALTER TABLE `inventory_transaction` ADD INDEX `idx_inv_tx_weight_pending` (`ware_code`, `pallet_code`, `type`, `weight_status`)',
    'SELECT 1'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 4. Seed configurable weight unit in sys_config (default: kg).
INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'Inventory Transaction Weight Unit',
    'inventory.transaction.weight.unit',
    'kg',
    'Y',
    'admin',
    NOW(),
    'Display and export unit for inventory transaction weight (default: kg)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'inventory.transaction.weight.unit'
);
