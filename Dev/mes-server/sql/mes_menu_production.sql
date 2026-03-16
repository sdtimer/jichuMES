-- ============================================================
-- 联塑机器MES系统 - 生产管理菜单初始化脚本
-- Version: V1.0 Standard Edition
-- Date: 2026-02-10
-- ============================================================

-- ----------------------------
-- 1. 一级菜单：生产管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产管理', 0, 3, 'production', NULL, 1, 0, 'M', '0', '0', '', 'list', 'admin', sysdate(), '', NULL, 'MES生产管理目录');

SET @parentId = LAST_INSERT_ID();

-- ----------------------------
-- 2. 二级菜单：生产订单
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产订单', @parentId, 1, 'order', 'mes/production/order/index', 1, 0, 'C', '0', '0', 'mes:production:order:list', 'documentation', 'admin', sysdate(), '', NULL, '生产订单菜单');

SET @orderMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('订单查询', @orderMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:production:order:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('订单新增', @orderMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:production:order:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('订单修改', @orderMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:production:order:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('订单删除', @orderMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:production:order:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('订单导出', @orderMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:production:order:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 3. 二级菜单：工单管理
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单管理', @parentId, 2, 'workorder', 'mes/production/workorder/index', 1, 0, 'C', '0', '0', 'mes:production:workorder:list', 'clipboard', 'admin', sysdate(), '', NULL, '工单管理菜单');

SET @woMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单查询', @woMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单新增', @woMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单修改', @woMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单删除', @woMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单导出', @woMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 4. 二级菜单：报工记录
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工记录', @parentId, 3, 'report', 'mes/production/report/index', 1, 0, 'C', '0', '0', 'mes:production:report:list', 'form', 'admin', sysdate(), '', NULL, '报工记录菜单');

SET @reportMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工查询', @reportMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工新增', @reportMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工导出', @reportMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 5. 为admin角色(role_id=1)分配所有生产管理菜单权限
-- ----------------------------
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:production:%';
