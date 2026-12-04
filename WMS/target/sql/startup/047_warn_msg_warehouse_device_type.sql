-- WCS设备运行日志增加仓库和设备类型快照，并初始化设备类型字典。
SET @schema_name = DATABASE();

SELECT IF(
  EXISTS(
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'warn_msg' AND COLUMN_NAME = 'ware_code'
  ),
  'SELECT ''warn_msg.ware_code already exists''',
  'ALTER TABLE `warn_msg` ADD COLUMN `ware_code` varchar(50) NULL COMMENT ''仓库编码'' AFTER `code`'
) INTO @ddl;
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT IF(
  EXISTS(
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'warn_msg' AND COLUMN_NAME = 'device_type'
  ),
  'SELECT ''warn_msg.device_type already exists''',
  'ALTER TABLE `warn_msg` ADD COLUMN `device_type` varchar(20) NULL COMMENT ''设备类型，字典wcs_device_type'' AFTER `ware_code`'
) INTO @ddl;
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT IF(
  EXISTS(
    SELECT 1 FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = @schema_name AND TABLE_NAME = 'warn_msg'
      AND INDEX_NAME = 'idx_warn_msg_ware_device_time'
  ),
  'SELECT ''warn_msg.idx_warn_msg_ware_device_time already exists''',
  'ALTER TABLE `warn_msg` ADD KEY `idx_warn_msg_ware_device_time` (`ware_code`, `device_type`, `log_time`)'
) INTO @ddl;
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

INSERT INTO `sys_dict_type`
(`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 'WCS设备类型', 'wcs_device_type', '0', 'system', NOW(), 'WCS runtime log device type'
WHERE NOT EXISTS (
  SELECT 1 FROM `sys_dict_type` WHERE `dict_type` = 'wcs_device_type'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT values_to_insert.dict_sort,
       values_to_insert.dict_label,
       values_to_insert.dict_label_en,
       values_to_insert.dict_value,
       'wcs_device_type', '0', 'system', NOW(), 'WCS device type'
FROM (
  SELECT 1 AS dict_sort, '扫码器' AS dict_label, 'Scanner' AS dict_label_en, '1' AS dict_value
  UNION ALL SELECT 2, '四向车', 'Four-way Shuttle', '2'
  UNION ALL SELECT 3, '输送线', 'Conveyor', '3'
  UNION ALL SELECT 4, '码垛机器人', 'Palletizing Robot', '4'
  UNION ALL SELECT 5, '两向车/提升机', 'Two-way Shuttle / Lift', '5'
  UNION ALL SELECT 6, 'Miniload', 'Miniload', '6'
) values_to_insert
WHERE NOT EXISTS (
  SELECT 1
  FROM `sys_dict_data` existing
  WHERE existing.`dict_type` = 'wcs_device_type'
    AND existing.`dict_value` = values_to_insert.dict_value
);
