-- Add QUERYING flow status to p9_flow_status dictionary for P9 async inbound querying.
-- Idempotent startup migration.

INSERT INTO `sys_dict_data`
    (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT
    0,
    '查询中 / Querying',
    'QUERYING',
    'p9_flow_status',
    '',
    'warning',
    'N',
    '0',
    'admin',
    NOW(),
    'P9 carton inbound recorded locally and waiting for async Seagate IT query result'
WHERE NOT EXISTS (
    SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'p9_flow_status' AND `dict_value` = 'QUERYING'
);
