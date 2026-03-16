-- ============================================================
-- 联塑机器MES系统 - 基础数据管理菜单初始化脚本
-- Version: V1.0 Standard Edition
-- Date: 2026-02-10
-- ============================================================

-- ----------------------------
-- 1. 一级菜单：基础数据管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('基础数据管理', 0, 2, 'basedata', NULL, 1, 0, 'M', '0', '0', '', 'database', 'admin', sysdate(), '', NULL, 'MES基础数据管理目录');

-- 获取一级菜单ID（假设为最新插入的ID）
SET @parentId = LAST_INSERT_ID();

-- ----------------------------
-- 2. 二级菜单：车间管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间管理', @parentId, 1, 'workshop', 'mes/basedata/workshop/index', 1, 0, 'C', '0', '0', 'mes:basedata:workshop:list', 'building', 'admin', sysdate(), '', NULL, '车间管理菜单');

SET @workshopMenuId = LAST_INSERT_ID();

-- 车间管理按钮
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间查询', @workshopMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:workshop:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间新增', @workshopMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:workshop:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间修改', @workshopMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:workshop:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间删除', @workshopMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:workshop:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('车间导出', @workshopMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:workshop:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 3. 二级菜单：生产线管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线管理', @parentId, 2, 'line', 'mes/basedata/line/index', 1, 0, 'C', '0', '0', 'mes:basedata:line:list', 'cascader', 'admin', sysdate(), '', NULL, '生产线管理菜单');

SET @lineMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线查询', @lineMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:line:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线新增', @lineMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:line:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线修改', @lineMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:line:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线删除', @lineMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:line:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产线导出', @lineMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:line:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 4. 二级菜单：设备管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备管理', @parentId, 3, 'equipment', 'mes/basedata/equipment/index', 1, 0, 'C', '0', '0', 'mes:basedata:equipment:list', 'server', 'admin', sysdate(), '', NULL, '设备管理菜单');

SET @equipMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备查询', @equipMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:equipment:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备新增', @equipMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:equipment:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备修改', @equipMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:equipment:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备删除', @equipMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:equipment:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('设备导出', @equipMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:equipment:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 5. 二级菜单：班次管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次管理', @parentId, 4, 'shift', 'mes/basedata/shift/index', 1, 0, 'C', '0', '0', 'mes:basedata:shift:list', 'time', 'admin', sysdate(), '', NULL, '班次管理菜单');

SET @shiftMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次查询', @shiftMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:shift:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次新增', @shiftMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:shift:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次修改', @shiftMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:shift:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次删除', @shiftMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:shift:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('班次导出', @shiftMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:shift:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 6. 二级菜单：员工管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工管理', @parentId, 5, 'employee', 'mes/basedata/employee/index', 1, 0, 'C', '0', '0', 'mes:basedata:employee:list', 'peoples', 'admin', sysdate(), '', NULL, '员工管理菜单');

SET @empMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工查询', @empMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:employee:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工新增', @empMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:employee:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工修改', @empMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:employee:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工删除', @empMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:employee:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('员工导出', @empMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:employee:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 7. 二级菜单：物料管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料管理', @parentId, 6, 'material', 'mes/basedata/material/index', 1, 0, 'C', '0', '0', 'mes:basedata:material:list', 'component', 'admin', sysdate(), '', NULL, '物料管理菜单');

SET @materialMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料查询', @materialMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:material:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料新增', @materialMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:material:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料修改', @materialMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:material:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料删除', @materialMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:material:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('物料导出', @materialMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:material:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 8. 为admin角色(role_id=1)分配所有基础数据菜单权限
-- ----------------------------
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:basedata:%';
