-- ============================================================
-- 联塑机器MES系统 - 客户管理建表与菜单初始化脚本
-- Version: V1.2 Standard Edition
-- Date: 2026-02-11
-- ============================================================

-- ----------------------------
-- 1. 客户表
-- ----------------------------
CREATE TABLE IF NOT EXISTS mes_customer (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Customer ID / 客户ID',
    customer_code   VARCHAR(64)     NOT NULL COMMENT 'Customer Code / 客户编码',
    customer_name   VARCHAR(256)    NOT NULL COMMENT 'Customer Name / 客户名称',
    short_name      VARCHAR(128)    COMMENT 'Short Name / 客户简称',
    contact_person  VARCHAR(64)     COMMENT 'Contact Person / 联系人',
    contact_phone   VARCHAR(32)     COMMENT 'Contact Phone / 联系电话',
    email           VARCHAR(128)    COMMENT 'Email / 电子邮箱',
    address         VARCHAR(512)    COMMENT 'Address / 地址',
    country         VARCHAR(64)     COMMENT 'Country / 国家',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_customer_code (customer_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Customer / 客户表';

-- ----------------------------
-- 2. 菜单：客户管理（挂在基础数据管理下）
-- ----------------------------
-- 获取基础数据管理一级菜单ID
SET @basedataParentId = (SELECT menu_id FROM sys_menu WHERE menu_name = '基础数据管理' AND parent_id = 0 LIMIT 1);

-- 二级菜单：客户管理
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户管理', @basedataParentId, 7, 'customer', 'mes/basedata/customer/index', 1, 0, 'C', '0', '0', 'mes:basedata:customer:list', 'peoples', 'admin', sysdate(), '', NULL, '客户管理菜单');

SET @customerMenuId = LAST_INSERT_ID();

-- 客户管理按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户查询', @customerMenuId, 1, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:customer:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户新增', @customerMenuId, 2, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:customer:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户修改', @customerMenuId, 3, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:customer:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户删除', @customerMenuId, 4, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:customer:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('客户导出', @customerMenuId, 5, '', '', 1, 0, 'F', '0', '0', 'mes:basedata:customer:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 3. 为admin角色分配客户管理菜单权限
-- ----------------------------
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:basedata:customer:%';
