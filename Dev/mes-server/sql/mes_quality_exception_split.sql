-- =============================================
-- 质量管理与异常管理模块分离 SQL 迁移脚本
-- 执行日期: 2026-02-11
-- 说明: 将异常管理从质量管理子菜单提升为独立一级菜单
-- =============================================

-- 1. 将原"异常管理"菜单(2087)改为一级菜单，并修改为目录类型
UPDATE sys_menu 
SET parent_id = 0, 
    order_num = 6,
    path = 'exception',
    component = 'Layout',
    menu_type = 'M',
    visible = '0',
    status = '0',
    perms = '',
    icon = 'warning',
    remark = '异常管理菜单'
WHERE menu_id = 2087;

-- 2. 新增质检统计子菜单（如果不存在）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '质检统计', 2081, 2, 'statistics', 'mes/quality/statistics/index', 1, 0, 'C', '0', '0', 'mes:quality:statistics:list', 'chart', 'admin', sysdate(), '质检统计菜单'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '质检统计' AND parent_id = 2081);

-- 3. 新增异常看板子菜单（如果不存在）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常看板', 2087, 1, 'dashboard', 'mes/exception/dashboard/index', 1, 0, 'C', '0', '0', 'mes:exception:dashboard:view', 'dashboard', 'admin', sysdate(), '异常看板菜单'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '异常看板' AND parent_id = 2087);

-- 4. 新增异常记录子菜单（如果不存在）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录', 2087, 2, 'record', 'mes/exception/record/index', 1, 0, 'C', '0', '0', 'mes:exception:record:list', 'list', 'admin', sysdate(), '异常记录菜单'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '异常记录' AND parent_id = 2087);

-- 获取异常记录菜单ID
SELECT @exceptionRecordMenuId := menu_id FROM sys_menu WHERE menu_name = '异常记录' AND parent_id = 2087 LIMIT 1;

-- 5. 新增异常分析子菜单（如果不存在）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常分析', 2087, 3, 'analysis', 'mes/exception/analysis/index', 1, 0, 'C', '0', '0', 'mes:exception:analysis:view', 'data-analysis', 'admin', sysdate(), '异常分析菜单'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE menu_name = '异常分析' AND parent_id = 2087);

-- 6. 为异常记录菜单添加按钮权限（如果不存在）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录查询', @exceptionRecordMenuId, 1, '#', '', 1, 0, 'F', '0', '0', 'mes:exception:record:query', '#', 'admin', sysdate(), ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'mes:exception:record:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录新增', @exceptionRecordMenuId, 2, '#', '', 1, 0, 'F', '0', '0', 'mes:exception:record:add', '#', 'admin', sysdate(), ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'mes:exception:record:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录修改', @exceptionRecordMenuId, 3, '#', '', 1, 0, 'F', '0', '0', 'mes:exception:record:edit', '#', 'admin', sysdate(), ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'mes:exception:record:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录删除', @exceptionRecordMenuId, 4, '#', '', 1, 0, 'F', '0', '0', 'mes:exception:record:remove', '#', 'admin', sysdate(), ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'mes:exception:record:remove');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
SELECT '异常记录导出', @exceptionRecordMenuId, 5, '#', '', 1, 0, 'F', '0', '0', 'mes:exception:record:export', '#', 'admin', sysdate(), ''
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'mes:exception:record:export');

-- 7. 删除原来挂在2087下的旧按钮权限（如果存在）
DELETE FROM sys_menu 
WHERE parent_id = 2087 
AND menu_type = 'F' 
AND perms LIKE 'mes:quality:exception:%';

-- 8. 为admin角色分配新菜单权限
INSERT IGNORE INTO sys_role_menu (role_id, menu_id)
SELECT 1, menu_id 
FROM sys_menu 
WHERE menu_name IN ('质检统计', '异常看板', '异常记录', '异常分析')
OR (parent_id = @exceptionRecordMenuId AND menu_type = 'F');

-- 9. 验证菜单结构
SELECT 
    m1.menu_id,
    m1.menu_name,
    m1.parent_id,
    m2.menu_name as parent_name,
    m1.path,
    m1.order_num,
    m1.component
FROM sys_menu m1
LEFT JOIN sys_menu m2 ON m1.parent_id = m2.menu_id
WHERE m1.menu_name LIKE '%质量%' OR m1.menu_name LIKE '%质检%' OR m1.menu_name LIKE '%异常%'
ORDER BY m1.parent_id, m1.order_num;

-- =============================================
-- 迁移完成
-- 新的菜单结构:
-- ├── 质量管理 (menu_id=2081, order_num=5)
-- │   ├── 质检记录 (order_num=1)
-- │   └── 质检统计 (order_num=2) [新增]
-- └── 异常管理 (menu_id=2087, order_num=6) [提升为一级目录]
--     ├── 异常看板 (order_num=1) [新增]
--     ├── 异常记录 (order_num=2) [新增]
--     │   ├── 异常记录查询 (按钮)
--     │   ├── 异常记录新增 (按钮)
--     │   ├── 异常记录修改 (按钮)
--     │   ├── 异常记录删除 (按钮)
--     │   └── 异常记录导出 (按钮)
--     └── 异常分析 (order_num=3) [新增]
-- =============================================
