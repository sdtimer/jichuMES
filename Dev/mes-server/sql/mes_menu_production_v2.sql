-- ============================================================
-- 联塑机器MES系统 - 生产计划+生产执行菜单重构脚本
-- Version: V2.0 Standard Edition
-- Date: 2026-02-11
-- 说明: 将原"生产管理"一级菜单拆分为"生产计划"和"生产执行"两个一级菜单
-- ============================================================

-- ----------------------------
-- 0. 清理旧菜单数据（先删除角色菜单关联，再删除菜单）
-- ----------------------------
DELETE FROM sys_role_menu WHERE menu_id IN (SELECT menu_id FROM sys_menu WHERE perms LIKE 'mes:production:%');
DELETE FROM sys_menu WHERE perms LIKE 'mes:production:%';
DELETE FROM sys_menu WHERE menu_name = '生产管理' AND parent_id = 0 AND path = 'production';
DELETE FROM sys_menu WHERE menu_name = '生产计划' AND parent_id = 0 AND path = 'plan';
DELETE FROM sys_menu WHERE menu_name = '生产执行' AND parent_id = 0 AND path = 'execution';

-- ============================================================
-- 一、生产计划模块
-- ============================================================

-- ----------------------------
-- 1. 一级菜单：生产计划
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产计划', 0, 3, 'plan', NULL, 1, 0, 'M', '0', '0', '', 'date', 'admin', sysdate(), '', NULL, 'MES生产计划目录');

SET @planParentId = LAST_INSERT_ID();

-- ----------------------------
-- 1.1 二级菜单：生产订单
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产订单', @planParentId, 1, 'order', 'mes/production/order/index', 1, 0, 'C', '0', '0', 'mes:production:order:list', 'documentation', 'admin', sysdate(), '', NULL, '生产订单菜单');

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
-- 1.2 二级菜单：工单管理（计划视角：CRUD + 派工 + 撤回）
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('工单管理', @planParentId, 2, 'workorder', 'mes/production/workorder/index', 1, 0, 'C', '0', '0', 'mes:production:workorder:list', 'clipboard', 'admin', sysdate(), '', NULL, '工单管理菜单');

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

-- ============================================================
-- 二、生产执行模块
-- ============================================================

-- ----------------------------
-- 2. 一级菜单：生产执行
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产执行', 0, 4, 'execution', NULL, 1, 0, 'M', '0', '0', '', 'skill', 'admin', sysdate(), '', NULL, 'MES生产执行目录');

SET @execParentId = LAST_INSERT_ID();

-- ----------------------------
-- 2.1 二级菜单：生产操作（执行视角：开始/暂停/恢复/完工/关闭）
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产操作', @execParentId, 1, 'operate', 'mes/production/execution/index', 1, 0, 'C', '0', '0', 'mes:production:workorder:list', 'guide', 'admin', sysdate(), '', NULL, '生产操作菜单');

SET @execMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('生产操作权限', @execMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:production:workorder:edit', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 2.2 二级菜单：报工记录
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工记录', @execParentId, 2, 'report', 'mes/production/report/index', 1, 0, 'C', '0', '0', 'mes:production:report:list', 'form', 'admin', sysdate(), '', NULL, '报工记录菜单');

SET @reportMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工查询', @reportMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工新增', @reportMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('报工导出', @reportMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:production:report:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 3. 为admin角色(role_id=1)分配所有生产菜单权限
-- ----------------------------
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:production:%';
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @planParentId);
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @execParentId);
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @execMenuId);
