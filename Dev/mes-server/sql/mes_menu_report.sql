-- 数据分析报表模块菜单及权限配置
-- 创建时间: 2026-02-13

-- ==================== 一级菜单: 数据分析 ====================
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
SELECT '数据分析', 'M', 'chart', 5, 'report', 'Layout', 0, 1, 0, NULL, 0, 'admin', NOW(), 'admin', NOW(), '数据分析报表模块'
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0);

SET @report_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0);

-- ==================== 二级菜单: 生产看板 ====================
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
SELECT '生产看板', 'C', 'dashboard', 1, 'dashboard', 'mes/report/dashboard/index', 0, 1, 0, 'mes:report:dashboard', @report_parent_id, 'admin', NOW(), 'admin', NOW(), '生产看板'
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '生产看板' AND parent_id = @report_parent_id);

SET @dashboard_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '生产看板' AND parent_id = @report_parent_id);

-- 生产看板按钮权限
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
VALUES 
    ('查询', 'F', '', 1, '', '', 0, 0, 0, 'mes:report:dashboard:query', @dashboard_id, 'admin', NOW(), 'admin', NOW(), ''),
    ('导出', 'F', '', 2, '', '', 0, 0, 0, 'mes:report:dashboard:export', @dashboard_id, 'admin', NOW(), 'admin', NOW(), '')
ON DUPLICATE KEY UPDATE status = 0;

-- ==================== 二级菜单: 日产量报表 ====================
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
SELECT '日产量报表', 'C', 'date', 2, 'daily', 'mes/report/daily/index', 0, 1, 0, 'mes:report:daily', @report_parent_id, 'admin', NOW(), 'admin', NOW(), '日产量报表'
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '日产量报表' AND parent_id = @report_parent_id);

SET @daily_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '日产量报表' AND parent_id = @report_parent_id);

-- 日产量报表按钮权限
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
VALUES 
    ('查询', 'F', '', 1, '', '', 0, 0, 0, 'mes:report:daily:query', @daily_id, 'admin', NOW(), 'admin', NOW(), ''),
    ('导出', 'F', '', 2, '', '', 0, 0, 0, 'mes:report:daily:export', @daily_id, 'admin', NOW(), 'admin', NOW(), '')
ON DUPLICATE KEY UPDATE status = 0;

-- ==================== 二级菜单: 月产量报表 ====================
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
SELECT '月产量报表', 'C', 'month', 3, 'monthly', 'mes/report/monthly/index', 0, 1, 0, 'mes:report:monthly', @report_parent_id, 'admin', NOW(), 'admin', NOW(), '月产量报表'
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '月产量报表' AND parent_id = @report_parent_id);

SET @monthly_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '月产量报表' AND parent_id = @report_parent_id);

-- 月产量报表按钮权限
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
VALUES 
    ('查询', 'F', '', 1, '', '', 0, 0, 0, 'mes:report:monthly:query', @monthly_id, 'admin', NOW(), 'admin', NOW(), ''),
    ('导出', 'F', '', 2, '', '', 0, 0, 0, 'mes:report:monthly:export', @monthly_id, 'admin', NOW(), 'admin', NOW(), '')
ON DUPLICATE KEY UPDATE status = 0;

-- ==================== 二级菜单: 异常统计 ====================
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
SELECT '异常统计', 'C', 'warning', 4, 'exception', 'mes/report/exception/index', 0, 1, 0, 'mes:report:exception', @report_parent_id, 'admin', NOW(), 'admin', NOW(), '异常统计'
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '异常统计' AND parent_id = @report_parent_id);

SET @exception_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '异常统计' AND parent_id = @report_parent_id);

-- 异常统计按钮权限
INSERT INTO sys_menu (menu_name, menu_type, icon, order_num, path, component, is_frame, is_cache, status, perms, parent_id, create_by, create_time, update_by, update_time, remark)
VALUES 
    ('查询', 'F', '', 1, '', '', 0, 0, 0, 'mes:report:exception:query', @exception_id, 'admin', NOW(), 'admin', NOW(), ''),
    ('导出', 'F', '', 2, '', '', 0, 0, 0, 'mes:report:exception:export', @exception_id, 'admin', NOW(), 'admin', NOW(), '')
ON DUPLICATE KEY UPDATE status = 0;

-- ==================== 为admin角色分配权限 ====================
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:report:%'
ON DUPLICATE KEY UPDATE role_id = 1;
