-- P1 raw material inbound sync-lock switch in sys_config.
-- true (default): lock newly received P1 raw material inventory until Seagate postEvents succeeds.
-- false: do not lock newly received P1 raw material inventory (existing locked rows remain untouched),
--        while still generating IN inventory_transaction records to sync with Seagate.

INSERT INTO `sys_config`
    (`config_name`, `config_key`, `config_value`, `config_type`, `create_by`, `create_time`, `remark`)
SELECT
    'P1入库同步锁开关',
    'p1.inbound.sync-lock.enabled',
    'true',
    'Y',
    'admin',
    NOW(),
    'Controls whether newly received P1 raw material inventory is locked until Seagate sync succeeds (true=lock, false=no lock while still syncing to Seagate)'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_config` WHERE `config_key` = 'p1.inbound.sync-lock.enabled'
);
