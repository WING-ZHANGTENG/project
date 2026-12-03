-- Support one P4 button request creating multiple whole-pallet outbound tasks.

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'p4_outbound_request'
       AND COLUMN_NAME = 'batch_request_id') = 0,
    'ALTER TABLE p4_outbound_request ADD COLUMN batch_request_id varchar(64) DEFAULT NULL COMMENT ''Batch idempotency key'' AFTER request_id',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'p4_outbound_request'
       AND COLUMN_NAME = 'requested_pallet_count') = 0,
    'ALTER TABLE p4_outbound_request ADD COLUMN requested_pallet_count int DEFAULT NULL COMMENT ''Requested whole-pallet count'' AFTER status',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'p4_outbound_request'
       AND COLUMN_NAME = 'created_pallet_count') = 0,
    'ALTER TABLE p4_outbound_request ADD COLUMN created_pallet_count int DEFAULT NULL COMMENT ''Actually created whole-pallet count'' AFTER requested_pallet_count',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'p4_outbound_request'
       AND INDEX_NAME = 'idx_p4_outbound_batch_request') = 0,
    'ALTER TABLE p4_outbound_request ADD INDEX idx_p4_outbound_batch_request (batch_request_id)',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE p4_outbound_request
SET batch_request_id = request_id,
    requested_pallet_count = 1,
    created_pallet_count = IF(task_info_id IS NULL, 0, 1)
WHERE batch_request_id IS NULL;
