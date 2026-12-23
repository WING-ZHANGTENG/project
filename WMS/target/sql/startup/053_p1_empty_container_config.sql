-- P1 empty container (BigNull / SmallNull / EmptyPallet) default item_info records and sys_config mappings.
-- Idempotent startup migration.

-- 1. Seed default item_info entries for P1 empty black totebox, empty carton, and empty pallet.
INSERT INTO `item_info`
    (`item_code`, `item_name`, `unit_code1`, `create_time`, `update_time`, `is_delete`)
SELECT
    'P1_EMPTY_BLACK',
    'Empty Black Totebox',
    'Pcs.',
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    0
WHERE NOT EXISTS (
    SELECT 1 FROM `item_info` WHERE `item_code` = 'P1_EMPTY_BLACK' AND IFNULL(`is_delete`, 0) = 0
);

INSERT INTO `item_info`
    (`item_code`, `item_name`, `unit_code1`, `create_time`, `update_time`, `is_delete`)
SELECT
    'P1_EMPTY_CARTON',
    'Empty Carton',
    'Pcs.',
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    0
WHERE NOT EXISTS (
    SELECT 1 FROM `item_info` WHERE `item_code` = 'P1_EMPTY_CARTON' AND IFNULL(`is_delete`, 0) = 0
);

INSERT INTO `item_info`
    (`item_code`, `item_name`, `unit_code1`, `create_time`, `update_time`, `is_delete`)
SELECT
    'P1_EMPTY_PALLET',
    'Empty Pallet',
    'Pcs.',
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'),
    0
WHERE NOT EXISTS (
    SELECT 1 FROM `item_info` WHERE `item_code` = 'P1_EMPTY_PALLET' AND IFNULL(`is_delete`, 0) = 0
);

-- 2. Configure sys_config mappings for P1 empty container item codes.
INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P1 Empty Black Totebox Item Code',
    'p1.empty.black.item-code',
    'P1_EMPTY_BLACK',
    'Y',
    'admin',
    NOW(),
    'Default item_code in item_info used when P1 receives BigNull (empty black totebox)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p1.empty.black.item-code'
);

INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P1 Empty Carton Item Code',
    'p1.empty.carton.item-code',
    'P1_EMPTY_CARTON',
    'Y',
    'admin',
    NOW(),
    'Default item_code in item_info used when P1 receives SmallNull (empty carton)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p1.empty.carton.item-code'
);

INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P1 Empty Pallet Item Code',
    'p1.empty.pallet.item-code',
    'P1_EMPTY_PALLET',
    'Y',
    'admin',
    NOW(),
    'Default item_code in item_info used when P1 receives EmptyPallet (empty pallet)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p1.empty.pallet.item-code'
);
