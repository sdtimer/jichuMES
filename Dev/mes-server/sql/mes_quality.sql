-- ----------------------------
-- 质量管理模块 - 建表 + 菜单 + 权限
-- ----------------------------

-- ----------------------------
-- 1. 质检记录表
-- ----------------------------
DROP TABLE IF EXISTS `mes_quality_check`;
CREATE TABLE `mes_quality_check` (
  `id`              bigint(20)    NOT NULL AUTO_INCREMENT  COMMENT '质检ID',
  `check_code`      varchar(64)   NOT NULL                 COMMENT '质检编码',
  `wo_id`           bigint(20)    DEFAULT NULL              COMMENT '工单ID',
  `wo_code`         varchar(64)   DEFAULT NULL              COMMENT '工单编码',
  `material_id`     bigint(20)    DEFAULT NULL              COMMENT '物料ID',
  `material_code`   varchar(64)   DEFAULT NULL              COMMENT '物料编码',
  `material_name`   varchar(128)  DEFAULT NULL              COMMENT '物料名称',
  `line_id`         bigint(20)    DEFAULT NULL              COMMENT '产线ID',
  `line_name`       varchar(128)  DEFAULT NULL              COMMENT '产线名称',
  `check_type`      varchar(20)   NOT NULL                 COMMENT '检验类型 (FIRST/PATROL/FINAL)',
  `result`          varchar(20)   NOT NULL                 COMMENT '检验结果 (PASS/FAIL)',
  `inspector_id`    bigint(20)    DEFAULT NULL              COMMENT '检验员ID',
  `inspector_name`  varchar(64)   DEFAULT NULL              COMMENT '检验员名称',
  `check_time`      datetime      DEFAULT NULL              COMMENT '检验时间',
  `sample_qty`      int(11)       DEFAULT 0                 COMMENT '抽样数量',
  `pass_qty`        int(11)       DEFAULT 0                 COMMENT '合格数量',
  `fail_qty`        int(11)       DEFAULT 0                 COMMENT '不合格数量',
  `description`     varchar(500)  DEFAULT NULL              COMMENT '描述',
  `attachment`      varchar(500)  DEFAULT NULL              COMMENT '附件路径',
  `del_flag`        tinyint(1)    DEFAULT 0                 COMMENT '删除标记 (0正常 1删除)',
  `create_by`       varchar(64)   DEFAULT ''                COMMENT '创建者',
  `create_time`     datetime      DEFAULT NULL              COMMENT '创建时间',
  `update_by`       varchar(64)   DEFAULT ''                COMMENT '更新者',
  `update_time`     datetime      DEFAULT NULL              COMMENT '更新时间',
  `remark`          varchar(500)  DEFAULT NULL              COMMENT '备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_check_code` (`check_code`),
  KEY `idx_wo_id` (`wo_id`),
  KEY `idx_check_type` (`check_type`),
  KEY `idx_result` (`result`),
  KEY `idx_check_time` (`check_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='质检记录表';

-- ----------------------------
-- 2. 质检明细表
-- ----------------------------
DROP TABLE IF EXISTS `mes_quality_check_detail`;
CREATE TABLE `mes_quality_check_detail` (
  `id`              bigint(20)    NOT NULL AUTO_INCREMENT  COMMENT '明细ID',
  `check_id`        bigint(20)    NOT NULL                 COMMENT '质检ID',
  `item_name`       varchar(128)  NOT NULL                 COMMENT '检验项名称',
  `item_result`     varchar(20)   NOT NULL                 COMMENT '检验项结果 (PASS/FAIL)',
  `description`     varchar(500)  DEFAULT NULL              COMMENT '描述',
  `attachment`      varchar(500)  DEFAULT NULL              COMMENT '附件路径',
  `del_flag`        tinyint(1)    DEFAULT 0                 COMMENT '删除标记 (0正常 1删除)',
  `create_by`       varchar(64)   DEFAULT ''                COMMENT '创建者',
  `create_time`     datetime      DEFAULT NULL              COMMENT '创建时间',
  `update_by`       varchar(64)   DEFAULT ''                COMMENT '更新者',
  `update_time`     datetime      DEFAULT NULL              COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_check_id` (`check_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='质检明细表';

-- ----------------------------
-- 3. 异常记录表
-- ----------------------------
DROP TABLE IF EXISTS `mes_exception`;
CREATE TABLE `mes_exception` (
  `id`              bigint(20)    NOT NULL AUTO_INCREMENT  COMMENT '异常ID',
  `exception_code`  varchar(64)   NOT NULL                 COMMENT '异常编码',
  `title`           varchar(200)  NOT NULL                 COMMENT '异常标题',
  `exception_type`  varchar(20)   NOT NULL                 COMMENT '异常类型 (QUALITY/EQUIPMENT/MATERIAL/SAFETY/OTHER)',
  `severity`        varchar(20)   NOT NULL                 COMMENT '严重程度 (LOW/MEDIUM/HIGH/CRITICAL)',
  `wo_id`           bigint(20)    DEFAULT NULL              COMMENT '工单ID',
  `wo_code`         varchar(64)   DEFAULT NULL              COMMENT '工单编码',
  `line_id`         bigint(20)    DEFAULT NULL              COMMENT '产线ID',
  `line_name`       varchar(128)  DEFAULT NULL              COMMENT '产线名称',
  `check_id`        bigint(20)    DEFAULT NULL              COMMENT '关联质检ID',
  `reporter_id`     bigint(20)    DEFAULT NULL              COMMENT '上报人ID',
  `reporter_name`   varchar(64)   DEFAULT NULL              COMMENT '上报人名称',
  `report_time`     datetime      DEFAULT NULL              COMMENT '上报时间',
  `assignee_id`     bigint(20)    DEFAULT NULL              COMMENT '处理人ID',
  `assignee_name`   varchar(64)   DEFAULT NULL              COMMENT '处理人名称',
  `assign_time`     datetime      DEFAULT NULL              COMMENT '分配时间',
  `handle_result`   varchar(500)  DEFAULT NULL              COMMENT '处理结果',
  `handle_time`     datetime      DEFAULT NULL              COMMENT '处理时间',
  `close_time`      datetime      DEFAULT NULL              COMMENT '关闭时间',
  `close_by`        varchar(64)   DEFAULT NULL              COMMENT '关闭人',
  `description`     varchar(500)  DEFAULT NULL              COMMENT '描述',
  `attachment`      varchar(500)  DEFAULT NULL              COMMENT '附件路径',
  `status`          varchar(20)   NOT NULL DEFAULT 'REPORTED' COMMENT '状态 (REPORTED/ASSIGNED/HANDLING/CLOSED)',
  `del_flag`        tinyint(1)    DEFAULT 0                 COMMENT '删除标记 (0正常 1删除)',
  `create_by`       varchar(64)   DEFAULT ''                COMMENT '创建者',
  `create_time`     datetime      DEFAULT NULL              COMMENT '创建时间',
  `update_by`       varchar(64)   DEFAULT ''                COMMENT '更新者',
  `update_time`     datetime      DEFAULT NULL              COMMENT '更新时间',
  `remark`          varchar(500)  DEFAULT NULL              COMMENT '备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exception_code` (`exception_code`),
  KEY `idx_wo_id` (`wo_id`),
  KEY `idx_exception_type` (`exception_type`),
  KEY `idx_status` (`status`),
  KEY `idx_severity` (`severity`),
  KEY `idx_report_time` (`report_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COMMENT='异常记录表';

-- ----------------------------
-- 4. 菜单: 质量管理（一级菜单）
-- ----------------------------
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质量管理', 0, 5, 'quality', NULL, 1, 0, 'M', '0', '0', '', 'checkbox', 'admin', sysdate(), '', NULL, '质量管理目录');

-- 获取质量管理菜单ID
SET @qualityMenuId = LAST_INSERT_ID();

-- 4.1 质检记录菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质检记录', @qualityMenuId, 1, 'check', 'mes/quality/check/index', 1, 0, 'C', '0', '0', 'mes:quality:check:list', 'form', 'admin', sysdate(), '', NULL, '质检记录菜单');

SET @checkMenuId = LAST_INSERT_ID();

-- 质检记录按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质检记录查询', @checkMenuId, 1, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:check:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质检记录新增', @checkMenuId, 2, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:check:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质检记录删除', @checkMenuId, 3, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:check:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('质检记录导出', @checkMenuId, 4, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:check:export', '#', 'admin', sysdate(), '', NULL, '');

-- 4.2 异常管理菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常管理', @qualityMenuId, 2, 'exception', 'mes/quality/exception/index', 1, 0, 'C', '0', '0', 'mes:quality:exception:list', 'bug', 'admin', sysdate(), '', NULL, '异常管理菜单');

SET @exceptionMenuId = LAST_INSERT_ID();

-- 异常管理按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常记录查询', @exceptionMenuId, 1, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:exception:query', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常记录新增', @exceptionMenuId, 2, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:exception:add', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常记录修改', @exceptionMenuId, 3, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:exception:edit', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常记录删除', @exceptionMenuId, 4, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:exception:remove', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('异常记录导出', @exceptionMenuId, 5, '#', '', 1, 0, 'F', '0', '0', 'mes:quality:exception:export', '#', 'admin', sysdate(), '', NULL, '');

-- ----------------------------
-- 5. 为admin角色(roleId=1)分配所有质量管理权限
-- ----------------------------
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:quality:%';
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @qualityMenuId);
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @checkMenuId);
INSERT IGNORE INTO sys_role_menu (role_id, menu_id) VALUES (1, @exceptionMenuId);
