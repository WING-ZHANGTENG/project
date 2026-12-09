-- P4 test inbound configuration.
-- An empty carton-code list disables the test shortcut completely.

INSERT INTO sys_config
    (config_name, config_key, config_value, config_type, create_by, create_time, remark)
SELECT
    'P4测试箱码列表',
    'xj.p4.test.cartonCodes',
    '',
    'Y',
    'admin',
    NOW(),
    'Comma-separated P4 test carton IDs; empty disables test inbound'
WHERE NOT EXISTS (
    SELECT 1 FROM sys_config WHERE config_key = 'xj.p4.test.cartonCodes'
);

INSERT INTO sys_config
    (config_name, config_key, config_value, config_type, create_by, create_time, remark)
SELECT
    'P4测试物料编码',
    'xj.p4.test.itemCode',
    '',
    'Y',
    'admin',
    NOW(),
    'Required local item code used by configured P4 test carton IDs'
WHERE NOT EXISTS (
    SELECT 1 FROM sys_config WHERE config_key = 'xj.p4.test.itemCode'
);

INSERT INTO sys_config
    (config_name, config_key, config_value, config_type, create_by, create_time, remark)
SELECT
    'P4测试入库数量',
    'xj.p4.test.quantity',
    '1',
    'Y',
    'admin',
    NOW(),
    'Positive inbound quantity used by configured P4 test carton IDs'
WHERE NOT EXISTS (
    SELECT 1 FROM sys_config WHERE config_key = 'xj.p4.test.quantity'
);

INSERT INTO sys_config
    (config_name, config_key, config_value, config_type, create_by, create_time, remark)
SELECT
    'P4测试入库是否锁定',
    'xj.p4.test.syncLockStatus',
    '1',
    'Y',
    'admin',
    NOW(),
    'P4 test inventory lock: 0-unlocked, 1-locked and manually retry PWAIN'
WHERE NOT EXISTS (
    SELECT 1 FROM sys_config WHERE config_key = 'xj.p4.test.syncLockStatus'
);
