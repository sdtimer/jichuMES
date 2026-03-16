-- =============================================
-- 生产计划与生产执行模块菜单优化 SQL 脚本
-- 执行日期: 2026-02-11
-- 说明: 完善生产计划和生产执行菜单结构，新增生产看板
-- =============================================

-- 1. 查询当前生产相关菜单ID
SELECT menu_id, menu_name, parent_id, path FROM sys_menu 
WHERE menu_name IN ('生产计划', '生产执行', '生产订单', '生产操作') 
ORDER BY menu_id;

-- 2. 在生产计划下新增工单管理菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES 
('工单管理', 2054, 2, 'workorder', 'mes/production/workorder/index', 1, 0, 'C', '0', '0', 'mes:production:workorder:list', 'list', 'admin', sysdate(), '工单管理菜单');

-- 3. 在生产计划下新增生产看板菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES 
('生产看板', 2054, 3, 'dashboard', 'mes/production/dashboard/index', 1, 0, 'C', '0', '0', 'mes:production:dashboard:view', 'dashboard', 'admin', sysdate(), '生产看板菜单');

-- 4. 在生产执行下新增报工记录菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES 
('报工记录', 2067, 2, 'report', 'mes/production/report/index', 1, 0, 'C', '0', '0', 'mes:production:report:list', 'edit', 'admin', sysdate(), '报工记录菜单');

-- 5. 为工单管理添加按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单查询', menu_id, 1, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:query', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单新增', menu_id, 2, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:add', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单修改', menu_id, 3, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:edit', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单删除', menu_id, 4, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:remove', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单导出', menu_id, 5, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:export', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '工单派工', menu_id, 6, '#', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:dispatch', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '工单管理' AND parent_id = 2054 LIMIT 1;

-- 6. 为报工记录添加按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '报工查询', menu_id, 1, '#', '', 1, 0, 'F', '0', '0', 'mes:production:report:query', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '报工记录' AND parent_id = 2067 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '报工提交', menu_id, 2, '#', '', 1, 0, 'F', '0', '0', 'mes:production:report:submit', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '报工记录' AND parent_id = 2067 LIMIT 1;

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '报工导出', menu_id, 3, '#', '', 1, 0, 'F', '0', '0', 'mes:production:report:export', '#', 'admin', sysdate(), ''
FROM sys_menu WHERE menu_name = '报工记录' AND parent_id = 2067 LIMIT 1;

-- 7. 为admin角色分配新菜单权限
INSERT IGNORE INTO sys_role_menu (role_id, menu_id)
SELECT 1, menu_id 
FROM sys_menu 
WHERE menu_name IN ('工单管理', '生产看板', '报工记录')
AND parent_id IN (2054, 2067);

-- 8. 为admin角色分配新按钮权限
INSERT IGNORE INTO sys_role_menu (role_id, menu_id)
SELECT 1, menu_id 
FROM sys_menu 
WHERE menu_type = 'F' 
AND parent_id IN (
    SELECT menu_id FROM sys_menu 
    WHERE menu_name IN ('工单管理', '报工记录') 
    AND parent_id IN (2054, 2067)
);

-- 9. 验证菜单结构
SELECT 
    m1.menu_id,
    m1.menu_name,
    m1.parent_id,
    m2.menu_name as parent_name,
    m1.path,
    m1.order_num,
    m1.component,
    m1.menu_type
FROM sys_menu m1
LEFT JOIN sys_menu m2 ON m1.parent_id = m2.menu_id
WHERE m1.menu_name LIKE '%生产%' OR m1.menu_name LIKE '%工单%' OR m1.menu_name LIKE '%报工%'
ORDER BY m1.parent_id, m1.order_num;

-- =============================================
-- 迁移完成
-- 新的菜单结构:
-- ├── 生产计划 (menu_id=2054, order_num=3)
-- │   ├── 生产订单 (order_num=1)
-- │   ├── 工单管理 (order_num=2) [新增]
-- │   └── 生产看板 (order_num=3) [新增]
-- └── 生产执行 (menu_id=2067, order_num=4)
--     ├── 生产操作 (order_num=1)
--     └── 报工记录 (order_num=2) [新增]
-- =============================================
