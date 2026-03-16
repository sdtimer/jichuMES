-- ============================================================
-- 联塑机器MES系统 - 基础数据管理 数据总览菜单增量脚本
-- Version: V1.1
-- Date: 2026-02-11
-- 说明: 在"基础数据管理"一级菜单下新增"数据总览"二级菜单
-- ============================================================

-- 获取"基础数据管理"一级菜单ID
SET @basedataParentId = (SELECT menu_id FROM sys_menu WHERE menu_name = '基础数据管理' AND parent_id = 0 LIMIT 1);

-- 将现有6个二级菜单的 order_num 依次后移 (+1)
UPDATE sys_menu SET order_num = order_num + 1 WHERE parent_id = @basedataParentId AND menu_type = 'C';

-- 新增"数据总览"二级菜单 (order_num = 1, 排在最前面)
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('数据总览', @basedataParentId, 1, 'overview', 'mes/basedata/overview/index', 1, 0, 'C', '0', '0', 'mes:basedata:overview:list', 'chart', 'admin', sysdate(), '', NULL, '基础数据总览仪表盘');

-- 为admin角色(role_id=1)分配新菜单权限
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, LAST_INSERT_ID();
