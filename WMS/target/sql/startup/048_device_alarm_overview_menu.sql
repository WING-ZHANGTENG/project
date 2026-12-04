-- 设备告警一览：与“货位一览”保持同一菜单层级，并复制其角色授权。
SET @location_overview_menu_id = (
  SELECT `menu_id`
  FROM `sys_menu`
  WHERE `menu_name` = '货位一览'
     OR `component` IN ('wms-base/CellInfo/index', 'wms-base/cellInfo/index')
  ORDER BY CASE WHEN `menu_name` = '货位一览' THEN 0 ELSE 1 END, `menu_id`
  LIMIT 1
);

SET @device_alarm_overview_menu_id = (
  SELECT `menu_id`
  FROM `sys_menu`
  WHERE `path` = 'deviceAlarmOverview'
     OR `component` = 'wms-base/DeviceAlarmOverview/index'
  ORDER BY `menu_id`
  LIMIT 1
);

SET @device_alarm_overview_new_id = IFNULL(
  @device_alarm_overview_menu_id,
  (SELECT IFNULL(MAX(`menu_id`), 0) + 1 FROM `sys_menu` menu_id_source)
);

INSERT INTO `sys_menu`
(`menu_id`, `menu_name`, `menu_name_en`, `parent_id`, `order_num`, `path`, `component`,
 `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`,
 `create_by`, `create_time`, `remark`)
SELECT @device_alarm_overview_new_id,
       '设备告警一览', 'Device Alarm Overview',
       location_menu.`parent_id`, location_menu.`order_num` + 1,
       'deviceAlarmOverview', 'wms-base/DeviceAlarmOverview/index',
       '1', '0', 'C', '0', '0',
       'wms-base:DeviceAlarmOverview:list', 'monitor',
       'system', NOW(), 'Device alarm overview at the same level as location overview'
FROM `sys_menu` location_menu
WHERE location_menu.`menu_id` = @location_overview_menu_id
  AND @device_alarm_overview_menu_id IS NULL;

SET @device_alarm_overview_menu_id = (
  SELECT `menu_id`
  FROM `sys_menu`
  WHERE `path` = 'deviceAlarmOverview'
     OR `component` = 'wms-base/DeviceAlarmOverview/index'
  ORDER BY `menu_id`
  LIMIT 1
);

-- 重复执行时也纠正层级、路由和权限，确保始终与货位一览同级。
UPDATE `sys_menu` target_menu
JOIN `sys_menu` location_menu ON location_menu.`menu_id` = @location_overview_menu_id
SET target_menu.`menu_name` = '设备告警一览',
    target_menu.`menu_name_en` = 'Device Alarm Overview',
    target_menu.`parent_id` = location_menu.`parent_id`,
    target_menu.`order_num` = location_menu.`order_num` + 1,
    target_menu.`path` = 'deviceAlarmOverview',
    target_menu.`component` = 'wms-base/DeviceAlarmOverview/index',
    target_menu.`menu_type` = 'C',
    target_menu.`visible` = '0',
    target_menu.`status` = '0',
    target_menu.`perms` = 'wms-base:DeviceAlarmOverview:list',
    target_menu.`icon` = 'monitor',
    target_menu.`update_by` = 'system',
    target_menu.`update_time` = NOW()
WHERE target_menu.`menu_id` = @device_alarm_overview_menu_id;

INSERT INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT DISTINCT source_role.`role_id`, @device_alarm_overview_menu_id
FROM `sys_role_menu` source_role
WHERE source_role.`menu_id` = @location_overview_menu_id
  AND @device_alarm_overview_menu_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM `sys_role_menu` existing_role
    WHERE existing_role.`role_id` = source_role.`role_id`
      AND existing_role.`menu_id` = @device_alarm_overview_menu_id
  );
