-- P1 outbound request page: reuse p4_outbound_button_config & p4_outbound_request
-- with strict ware_code isolation, backfill existing rows to P4, seed 5 P1 buttons,
-- and register the P1 Outbound Request menu under Outbound Management.

SET @schema_name = DATABASE();

-- 1. Add ware_code to p4_outbound_button_config and backfill existing rows to P4.
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_button_config'
       AND COLUMN_NAME = 'ware_code') = 0,
    'ALTER TABLE `p4_outbound_button_config` ADD COLUMN `ware_code` varchar(32) NOT NULL DEFAULT ''P4'' COMMENT ''Warehouse code (P1/P4)'' AFTER `id`',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `p4_outbound_button_config`
SET `ware_code` = 'P4'
WHERE `ware_code` IS NULL OR TRIM(`ware_code`) = '';

-- 2. Add outbound_type to p4_outbound_button_config (P1: out / unpack; P4: NULL).
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_button_config'
       AND COLUMN_NAME = 'outbound_type') = 0,
    'ALTER TABLE `p4_outbound_button_config` ADD COLUMN `outbound_type` varchar(32) DEFAULT NULL COMMENT ''P1 outbound type: out (C1 Pallet Lifter) / unpack (Unwrapping Station)'' AFTER `position_code`',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 3. Upgrade button_no unique index to (ware_code, button_no).
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_button_config'
       AND INDEX_NAME = 'uk_p4_outbound_ware_button_no') = 0,
    'ALTER TABLE `p4_outbound_button_config` ADD UNIQUE KEY `uk_p4_outbound_ware_button_no` (`ware_code`, `button_no`)',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_button_config'
       AND INDEX_NAME = 'uk_p4_outbound_button_no') > 0,
    'ALTER TABLE `p4_outbound_button_config` DROP INDEX `uk_p4_outbound_button_no`',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 4. Add ware_code to p4_outbound_request and backfill existing rows to P4.
SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_request'
       AND COLUMN_NAME = 'ware_code') = 0,
    'ALTER TABLE `p4_outbound_request` ADD COLUMN `ware_code` varchar(32) NOT NULL DEFAULT ''P4'' COMMENT ''Warehouse code (P1/P4)'' AFTER `id`',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `p4_outbound_request`
SET `ware_code` = 'P4'
WHERE `ware_code` IS NULL OR TRIM(`ware_code`) = '';

SET @ddl = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @schema_name
       AND TABLE_NAME = 'p4_outbound_request'
       AND INDEX_NAME = 'idx_p4_outbound_request_ware_time') = 0,
    'ALTER TABLE `p4_outbound_request` ADD INDEX `idx_p4_outbound_request_ware_time` (`ware_code`, `create_time`)',
    'SELECT 1'));
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 5. Seed the 5 default P1 outbound buttons (ware_code = 'P1').
-- Empty carton (EMPTY_CARTON) is intentionally not pre-seeded; operators can add it manually.
INSERT INTO `p4_outbound_button_config`
(`ware_code`, `button_no`, `button_name`, `button_name_en`, `button_color`, `outbound_type`, `goods_type`, `enabled`, `create_by`)
SELECT 'P1', 1, '成品出库', 'FG Pallet Outbound', '#0EA5E9', 'out', 'FINISHED_GOODS', 1, 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM `p4_outbound_button_config` WHERE `ware_code` = 'P1' AND `button_no` = 1
);

INSERT INTO `p4_outbound_button_config`
(`ware_code`, `button_no`, `button_name`, `button_name_en`, `button_color`, `outbound_type`, `goods_type`, `enabled`, `create_by`)
SELECT 'P1', 2, '空黑箱出库', 'Empty Totebox Outbound', '#10B981', 'out', 'EMPTY_TOTEBOX', 1, 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM `p4_outbound_button_config` WHERE `ware_code` = 'P1' AND `button_no` = 2
);

INSERT INTO `p4_outbound_button_config`
(`ware_code`, `button_no`, `button_name`, `button_name_en`, `button_color`, `outbound_type`, `goods_type`, `enabled`, `create_by`)
SELECT 'P1', 3, '空托盘出库', 'Master+Slave Pallet Outbound', '#6366F1', 'out', 'EMPTY_PALLET', 1, 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM `p4_outbound_button_config` WHERE `ware_code` = 'P1' AND `button_no` = 3
);

INSERT INTO `p4_outbound_button_config`
(`ware_code`, `button_no`, `button_name`, `button_name_en`, `button_color`, `outbound_type`, `goods_type`, `enabled`, `create_by`)
SELECT 'P1', 4, 'HDA 纸箱出库', 'HDA Carton Outbound', '#F59E0B', 'unpack', 'HDA', 1, 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM `p4_outbound_button_config` WHERE `ware_code` = 'P1' AND `button_no` = 4
);

INSERT INTO `p4_outbound_button_config`
(`ware_code`, `button_no`, `button_name`, `button_name_en`, `button_color`, `outbound_type`, `goods_type`, `enabled`, `create_by`)
SELECT 'P1', 5, 'PCB 料盒出库', 'PCB Totebox Outbound', '#EC4899', 'unpack', 'PCB', 1, 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM `p4_outbound_button_config` WHERE `ware_code` = 'P1' AND `button_no` = 5
);

-- 6. Register P1 Outbound Request menu below Outbound Management and grant role permissions.
SET @p1_outbound_parent_menu_id = (
    SELECT `menu_id` FROM `sys_menu`
    WHERE `menu_name` = '出库管理' AND `menu_type` IN ('M', 'C')
    ORDER BY `menu_id` LIMIT 1
);
SET @p1_outbound_menu_id = (
    SELECT `menu_id` FROM `sys_menu`
    WHERE `path` = 'p1OutboundRequest'
       OR `component` = 'wms-xj/P1OutboundRequest/index'
    ORDER BY `menu_id` LIMIT 1
);
SET @p1_outbound_new_menu_id = IFNULL(
    @p1_outbound_menu_id,
    (SELECT IFNULL(MAX(`menu_id`), 0) + 1 FROM `sys_menu` menu_id_source)
);

INSERT INTO `sys_menu`
(`menu_id`, `menu_name`, `menu_name_en`, `parent_id`, `order_num`, `path`, `component`,
 `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`,
 `create_by`, `create_time`, `remark`)
SELECT @p1_outbound_new_menu_id, 'P1 出库申请', 'P1 Outbound Request',
       @p1_outbound_parent_menu_id, 98, 'p1OutboundRequest',
       'wms-xj/P1OutboundRequest/index', '1', '0', 'C', '0', '0',
       'wms-xj:P1OutboundRequest:list', 'guide', 'system', NOW(),
       'P1 outbound request page (C1 Pallet Lifter / Unwrapping Station)'
WHERE @p1_outbound_parent_menu_id IS NOT NULL
  AND @p1_outbound_menu_id IS NULL;

SET @p1_outbound_menu_id = (
    SELECT `menu_id` FROM `sys_menu`
    WHERE `path` = 'p1OutboundRequest'
       OR `component` = 'wms-xj/P1OutboundRequest/index'
    ORDER BY `menu_id` LIMIT 1
);

INSERT INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT DISTINCT parent_role.`role_id`, @p1_outbound_menu_id
FROM `sys_role_menu` parent_role
WHERE parent_role.`menu_id` = @p1_outbound_parent_menu_id
  AND @p1_outbound_menu_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM `sys_role_menu` existing_role
    WHERE existing_role.`role_id` = parent_role.`role_id`
      AND existing_role.`menu_id` = @p1_outbound_menu_id
  );

-- 7. Stable P1 outbound goods-type dictionary codes with bilingual labels.
INSERT INTO `sys_dict_type`
(`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 'P1出库货物类型', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 outbound goods type'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_type` WHERE `dict_type` = 'p1_outbound_goods_type'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 1, '成品', 'FG Pallet', 'FINISHED_GOODS', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 finished goods'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'FINISHED_GOODS'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 2, '空黑箱', 'Empty Totebox', 'EMPTY_TOTEBOX', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 empty totebox'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'EMPTY_TOTEBOX'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 3, '空托盘', 'Master+Slave Pallet', 'EMPTY_PALLET', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 empty pallet stack'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'EMPTY_PALLET'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 4, '空纸箱', 'Empty Carton', 'EMPTY_CARTON', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 empty carton (reserved)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'EMPTY_CARTON'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 5, 'HDA 纸箱', 'HDA Carton', 'HDA', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 HDA carton raw material'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'HDA'
);

INSERT INTO `sys_dict_data`
(`dict_sort`, `dict_label`, `dict_label_en`, `dict_value`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT 6, 'PCB 料盒', 'PCB Totebox', 'PCB', 'p1_outbound_goods_type', '0', 'system', NOW(), 'P1 PCB totebox raw material'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p1_outbound_goods_type' AND `dict_value` = 'PCB'
);
