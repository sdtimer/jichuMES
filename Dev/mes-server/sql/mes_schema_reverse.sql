-- MySQL dump 10.13  Distrib 9.3.0, for macos15.2 (arm64)
--
-- Host: 127.0.0.1    Database: mes_liansu
-- ------------------------------------------------------
-- Server version	9.3.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `mes_liansu`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `mes_liansu` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `mes_liansu`;

--
-- Table structure for table `gen_table`
--

DROP TABLE IF EXISTS `gen_table`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gen_table` (
  `table_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '表名称',
  `table_comment` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '表描述',
  `sub_table_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '关联子表的表名',
  `sub_table_fk_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '子表关联的外键名',
  `class_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '实体类名称',
  `tpl_category` varchar(200) COLLATE utf8mb4_general_ci DEFAULT 'crud' COMMENT '使用的模板（crud单表操作 tree树表操作）',
  `tpl_web_type` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '前端模板类型（element-ui模版 element-plus模版）',
  `package_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成包路径',
  `module_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成模块名',
  `business_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成业务名',
  `function_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成功能名',
  `function_author` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成功能作者',
  `gen_type` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '生成代码方式（0zip压缩包 1自定义路径）',
  `gen_path` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '/' COMMENT '生成路径（不填默认项目路径）',
  `options` varchar(1000) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '其它生成选项',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`table_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='代码生成业务表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `gen_table_column`
--

DROP TABLE IF EXISTS `gen_table_column`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gen_table_column` (
  `column_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_id` bigint DEFAULT NULL COMMENT '归属表编号',
  `column_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列名称',
  `column_comment` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列描述',
  `column_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列类型',
  `java_type` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'JAVA类型',
  `java_field` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'JAVA字段名',
  `is_pk` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否主键（1是）',
  `is_increment` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否自增（1是）',
  `is_required` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否必填（1是）',
  `is_insert` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否为插入字段（1是）',
  `is_edit` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否编辑字段（1是）',
  `is_list` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否列表字段（1是）',
  `is_query` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否查询字段（1是）',
  `query_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT 'EQ' COMMENT '查询方式（等于、不等于、大于、小于、范围）',
  `html_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '显示类型（文本框、文本域、下拉框、复选框、单选框、日期控件）',
  `dict_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `sort` int DEFAULT NULL COMMENT '排序',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`column_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='代码生成业务表字段';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_customer`
--

DROP TABLE IF EXISTS `mes_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_customer` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Customer ID / 客户ID',
  `customer_code` varchar(64) NOT NULL COMMENT 'Customer Code / 客户编码',
  `customer_name` varchar(256) NOT NULL COMMENT 'Customer Name / 客户名称',
  `short_name` varchar(128) DEFAULT NULL COMMENT 'Short Name / 客户简称',
  `contact_person` varchar(64) DEFAULT NULL COMMENT 'Contact Person / 联系人',
  `contact_phone` varchar(32) DEFAULT NULL COMMENT 'Contact Phone / 联系电话',
  `email` varchar(128) DEFAULT NULL COMMENT 'Email / 电子邮箱',
  `address` varchar(512) DEFAULT NULL COMMENT 'Address / 地址',
  `country` varchar(64) DEFAULT NULL COMMENT 'Country / 国家',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_customer_code` (`customer_code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Customer / 客户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_employee`
--

DROP TABLE IF EXISTS `mes_employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_employee` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Employee ID / 员工ID',
  `emp_code` varchar(32) NOT NULL COMMENT 'Employee Code / 员工编号',
  `emp_name` varchar(64) NOT NULL COMMENT 'Employee Name / 员工姓名',
  `phone` varchar(32) DEFAULT NULL COMMENT 'Phone / 联系电话',
  `email` varchar(128) DEFAULT NULL COMMENT 'Email / 电子邮箱',
  `workshop_id` bigint DEFAULT NULL COMMENT 'Workshop ID / 所属车间ID',
  `line_id` bigint DEFAULT NULL COMMENT 'Production Line ID / 默认产线ID',
  `shift_id` bigint DEFAULT NULL COMMENT 'Shift ID / 默认班次ID',
  `position` varchar(32) DEFAULT NULL COMMENT 'Position (OPERATOR/INSPECTOR/SUPERVISOR) / 岗位',
  `user_id` bigint DEFAULT NULL COMMENT 'System User ID / 关联系统用户ID',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_emp_code` (`emp_code`),
  KEY `idx_emp_workshop` (`workshop_id`),
  KEY `idx_emp_line` (`line_id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Employee / 员工信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_equipment`
--

DROP TABLE IF EXISTS `mes_equipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_equipment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Equipment ID / 设备ID',
  `equip_code` varchar(64) NOT NULL COMMENT 'Equipment Code / 设备编码',
  `equip_name` varchar(128) NOT NULL COMMENT 'Equipment Name / 设备名称',
  `equip_type` varchar(32) DEFAULT NULL COMMENT 'Equipment Type / 设备类型',
  `line_id` bigint DEFAULT NULL COMMENT 'Production Line ID / 所属产线ID',
  `workshop_id` bigint DEFAULT NULL COMMENT 'Workshop ID / 所属车间ID',
  `brand` varchar(64) DEFAULT NULL COMMENT 'Brand / 品牌',
  `model` varchar(64) DEFAULT NULL COMMENT 'Model / 型号',
  `serial_number` varchar(128) DEFAULT NULL COMMENT 'Serial Number / 出厂编号',
  `purchase_date` date DEFAULT NULL COMMENT 'Purchase Date / 购入日期',
  `install_date` date DEFAULT NULL COMMENT 'Install Date / 安装日期',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_equip_code` (`equip_code`),
  KEY `idx_equip_line` (`line_id`),
  KEY `idx_equip_workshop` (`workshop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Equipment / 设备信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_exception`
--

DROP TABLE IF EXISTS `mes_exception`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_exception` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '异常ID',
  `exception_code` varchar(64) NOT NULL COMMENT '异常编码',
  `title` varchar(200) NOT NULL COMMENT '异常标题',
  `exception_type` varchar(20) NOT NULL COMMENT '异常类型 (QUALITY/EQUIPMENT/MATERIAL/SAFETY/OTHER)',
  `severity` varchar(20) NOT NULL COMMENT '严重程度 (LOW/MEDIUM/HIGH/CRITICAL)',
  `wo_id` bigint DEFAULT NULL COMMENT '工单ID',
  `wo_code` varchar(64) DEFAULT NULL COMMENT '工单编码',
  `line_id` bigint DEFAULT NULL COMMENT '产线ID',
  `line_name` varchar(128) DEFAULT NULL COMMENT '产线名称',
  `check_id` bigint DEFAULT NULL COMMENT '关联质检ID',
  `reporter_id` bigint DEFAULT NULL COMMENT '上报人ID',
  `reporter_name` varchar(64) DEFAULT NULL COMMENT '上报人名称',
  `report_time` datetime DEFAULT NULL COMMENT '上报时间',
  `assignee_id` bigint DEFAULT NULL COMMENT '处理人ID',
  `assignee_name` varchar(64) DEFAULT NULL COMMENT '处理人名称',
  `assign_time` datetime DEFAULT NULL COMMENT '分配时间',
  `handle_result` varchar(500) DEFAULT NULL COMMENT '处理结果',
  `handle_time` datetime DEFAULT NULL COMMENT '处理时间',
  `close_time` datetime DEFAULT NULL COMMENT '关闭时间',
  `close_by` varchar(64) DEFAULT NULL COMMENT '关闭人',
  `description` varchar(500) DEFAULT NULL COMMENT '描述',
  `attachment` varchar(500) DEFAULT NULL COMMENT '附件路径',
  `status` varchar(20) NOT NULL DEFAULT 'REPORTED' COMMENT '状态 (REPORTED/ASSIGNED/HANDLING/CLOSED)',
  `del_flag` tinyint(1) DEFAULT '0' COMMENT '删除标记 (0正常 1删除)',
  `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exception_code` (`exception_code`),
  KEY `idx_wo_id` (`wo_id`),
  KEY `idx_line_id` (`line_id`),
  KEY `idx_exception_type` (`exception_type`),
  KEY `idx_status` (`status`),
  KEY `idx_severity` (`severity`),
  KEY `idx_report_time` (`report_time`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='异常记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_iot_config`
--

DROP TABLE IF EXISTS `mes_iot_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_iot_config` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'IOT Config ID / IOT配置ID',
  `config_name` varchar(128) NOT NULL COMMENT 'Config Name / 配置名称',
  `line_id` bigint NOT NULL COMMENT 'Production Line ID / 生产线ID',
  `device_id` varchar(128) NOT NULL COMMENT 'IOT Device ID / IOT设备标识',
  `protocol` varchar(16) DEFAULT 'REST' COMMENT 'Protocol (REST/MQTT) / 通信协议',
  `endpoint_url` varchar(512) DEFAULT NULL COMMENT 'Endpoint URL / 接口地址',
  `mqtt_topic` varchar(256) DEFAULT NULL COMMENT 'MQTT Topic / MQTT主题',
  `data_type` varchar(16) NOT NULL COMMENT 'Data Type (LENGTH/WEIGHT/STATUS) / 数据类型',
  `poll_interval` int DEFAULT '5' COMMENT 'Poll Interval (seconds) / 轮询间隔(秒)',
  `data_mapping` text COMMENT 'Data Mapping (JSON) / 数据字段映射(JSON)',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `last_connect` datetime DEFAULT NULL COMMENT 'Last Connect Time / 最后连接时间',
  `connect_status` tinyint DEFAULT '0' COMMENT 'Connect Status (0=Disconnected,1=Connected) / 连接状态',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  KEY `idx_iotc_line` (`line_id`),
  KEY `idx_iotc_device` (`device_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='IOT Config / IOT配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_iot_data`
--

DROP TABLE IF EXISTS `mes_iot_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_iot_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'IOT Data ID / IOT数据ID',
  `device_id` varchar(128) NOT NULL COMMENT 'Device ID / IOT设备标识',
  `line_id` bigint DEFAULT NULL COMMENT 'Production Line ID / 生产线ID',
  `wo_id` bigint DEFAULT NULL COMMENT 'Work Order ID / 关联工单ID',
  `data_type` varchar(16) NOT NULL COMMENT 'Data Type (LENGTH/WEIGHT/STATUS) / 数据类型',
  `data_value` decimal(15,4) DEFAULT NULL COMMENT 'Data Value / 数据值',
  `data_unit` varchar(16) DEFAULT NULL COMMENT 'Data Unit / 数据单位',
  `status_value` varchar(32) DEFAULT NULL COMMENT 'Status Value (for STATUS type) / 状态值',
  `collect_time` datetime NOT NULL COMMENT 'Collect Time / 采集时间',
  `receive_time` datetime DEFAULT NULL COMMENT 'Receive Time / 接收时间',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_iot_device` (`device_id`),
  KEY `idx_iot_line` (`line_id`),
  KEY `idx_iot_wo` (`wo_id`),
  KEY `idx_iot_type` (`data_type`),
  KEY `idx_iot_collect_time` (`collect_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='IOT Data (Standard) / IOT数据表（基础版）';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_length_data`
--

DROP TABLE IF EXISTS `mes_length_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_length_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID / 主键ID',
  `device_id` varchar(128) NOT NULL COMMENT 'Device ID / IOT设备标识',
  `line_id` bigint NOT NULL COMMENT 'Production Line ID / 生产线ID',
  `wo_id` bigint DEFAULT NULL COMMENT 'Work Order ID / 关联工单ID',
  `current_length` decimal(15,2) DEFAULT NULL COMMENT 'Current Accumulated Length (m) / 当前累计长度(米)',
  `increment` decimal(15,2) DEFAULT NULL COMMENT 'Incremental Length (m) / 增量长度(米)',
  `speed` decimal(10,2) DEFAULT NULL COMMENT 'Line Speed (m/min) / 线速度(米/分钟)',
  `collect_time` datetime NOT NULL COMMENT 'Collect Time / 采集时间',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_ld_line` (`line_id`),
  KEY `idx_ld_wo` (`wo_id`),
  KEY `idx_ld_collect_time` (`collect_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Length Measurement Data / 计米数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_material`
--

DROP TABLE IF EXISTS `mes_material`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_material` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Material ID / 物料ID',
  `material_code` varchar(64) NOT NULL COMMENT 'Material Code / 物料编码',
  `material_name` varchar(256) NOT NULL COMMENT 'Material Name / 物料名称',
  `material_type` varchar(32) DEFAULT NULL COMMENT 'Material Type / 物料类型',
  `material_broad_code` varchar(64) DEFAULT NULL COMMENT 'Material Broad Code / 物料大类编码',
  `material_broad` varchar(128) DEFAULT NULL COMMENT 'Material Broad / 物料大类',
  `category` varchar(64) DEFAULT NULL COMMENT 'Category / 物料分类',
  `product_series` varchar(64) DEFAULT NULL COMMENT 'Product Series / 产品系列',
  `spec` varchar(256) DEFAULT NULL COMMENT 'Specification / 规格型号',
  `unit` varchar(16) DEFAULT 'm' COMMENT 'Unit (m/kg/pcs) / 计量单位',
  `upper_limit` decimal(10,3) DEFAULT NULL COMMENT 'Upper Limit (kg/m) / 米重上限',
  `lower_limit` decimal(10,3) DEFAULT NULL COMMENT 'Lower Limit (kg/m) / 米重下限',
  `standard_meter_weight` decimal(10,3) DEFAULT NULL COMMENT 'Standard Linear Density (kg/m) / 标准米重',
  `packing_weight` decimal(10,3) DEFAULT NULL COMMENT 'Packing Weight (kg) / 包装重量',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `erp_sync_time` datetime DEFAULT NULL COMMENT 'ERP Sync Time / ERP同步时间',
  `erp_code` varchar(64) DEFAULT NULL COMMENT 'ERP Code / ERP物料编码',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_material_code` (`material_code`),
  KEY `idx_product_series` (`product_series`),
  KEY `idx_material_broad` (`material_broad_code`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Material (Standard) / 物料信息表（基础版）';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_production_line`
--

DROP TABLE IF EXISTS `mes_production_line`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_production_line` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Line ID / 生产线ID',
  `line_code` varchar(64) NOT NULL COMMENT 'Line Code / 生产线编码',
  `line_name` varchar(128) NOT NULL COMMENT 'Line Name / 生产线名称',
  `workshop_id` bigint NOT NULL COMMENT 'Workshop ID / 所属车间ID',
  `line_type` varchar(32) DEFAULT NULL COMMENT 'Line Type (PIPE/PROFILE/SHEET) / 生产线类型',
  `capacity` decimal(10,2) DEFAULT NULL COMMENT 'Rated Capacity (m/h) / 额定产能(米/小时)',
  `iot_device_id` varchar(128) DEFAULT NULL COMMENT 'IOT Device ID / IOT设备标识',
  `iot_enable` tinyint DEFAULT '0' COMMENT 'IOT Enabled (0=No,1=Yes) / IOT启用',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_line_code` (`line_code`),
  KEY `idx_line_workshop` (`workshop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Production Line (Standard) / 生产线信息表（基础版）';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_production_order`
--

DROP TABLE IF EXISTS `mes_production_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_production_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Order ID / 订单ID',
  `order_code` varchar(64) NOT NULL COMMENT 'Order Code / 订单编码',
  `order_name` varchar(256) DEFAULT NULL COMMENT 'Order Name / 订单名称',
  `customer_name` varchar(256) DEFAULT NULL COMMENT 'Customer Name / 客户名称',
  `customer_code` varchar(64) DEFAULT NULL COMMENT 'Customer Code / 客户编码',
  `material_id` bigint NOT NULL COMMENT 'Material ID / 物料ID',
  `material_code` varchar(64) DEFAULT NULL COMMENT 'Material Code / 物料编码',
  `material_name` varchar(256) DEFAULT NULL COMMENT 'Material Name / 物料名称',
  `planned_qty` decimal(15,2) NOT NULL COMMENT 'Planned Quantity / 计划数量',
  `completed_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Completed Quantity / 完成数量',
  `unit` varchar(16) DEFAULT 'm' COMMENT 'Unit / 计量单位',
  `planned_start` date DEFAULT NULL COMMENT 'Planned Start Date / 计划开始日期',
  `planned_end` date DEFAULT NULL COMMENT 'Planned End Date / 计划结束日期',
  `actual_start` datetime DEFAULT NULL COMMENT 'Actual Start Time / 实际开始时间',
  `actual_end` datetime DEFAULT NULL COMMENT 'Actual End Time / 实际结束时间',
  `priority` int DEFAULT '0' COMMENT 'Priority (0=Normal,1=High,2=Urgent) / 优先级',
  `status` varchar(16) DEFAULT 'DRAFT' COMMENT 'Status (DRAFT/RELEASED/IN_PROGRESS/COMPLETED/CLOSED) / 订单状态',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_code` (`order_code`),
  KEY `idx_po_material` (`material_id`),
  KEY `idx_po_status` (`status`),
  KEY `idx_po_planned_start` (`planned_start`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Production Order / 生产订单表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_quality_check`
--

DROP TABLE IF EXISTS `mes_quality_check`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_quality_check` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '质检ID',
  `check_code` varchar(64) NOT NULL COMMENT '质检编码',
  `wo_id` bigint DEFAULT NULL COMMENT '工单ID',
  `wo_code` varchar(64) DEFAULT NULL COMMENT '工单编码',
  `material_id` bigint DEFAULT NULL COMMENT '物料ID',
  `material_code` varchar(64) DEFAULT NULL COMMENT '物料编码',
  `material_name` varchar(128) DEFAULT NULL COMMENT '物料名称',
  `line_id` bigint DEFAULT NULL COMMENT '产线ID',
  `line_name` varchar(128) DEFAULT NULL COMMENT '产线名称',
  `check_type` varchar(20) NOT NULL COMMENT '检验类型 (FIRST/PATROL/FINAL)',
  `result` varchar(20) NOT NULL COMMENT '检验结果 (PASS/FAIL)',
  `inspector_id` bigint DEFAULT NULL COMMENT '检验员ID',
  `inspector_name` varchar(64) DEFAULT NULL COMMENT '检验员名称',
  `check_time` datetime DEFAULT NULL COMMENT '检验时间',
  `sample_qty` int DEFAULT '0' COMMENT '抽样数量',
  `pass_qty` int DEFAULT '0' COMMENT '合格数量',
  `fail_qty` int DEFAULT '0' COMMENT '不合格数量',
  `description` varchar(500) DEFAULT NULL COMMENT '描述',
  `attachment` varchar(500) DEFAULT NULL COMMENT '附件路径',
  `del_flag` tinyint(1) DEFAULT '0' COMMENT '删除标记 (0正常 1删除)',
  `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_check_code` (`check_code`),
  KEY `idx_wo_id` (`wo_id`),
  KEY `idx_check_type` (`check_type`),
  KEY `idx_result` (`result`),
  KEY `idx_check_time` (`check_time`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='质检记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_quality_check_detail`
--

DROP TABLE IF EXISTS `mes_quality_check_detail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_quality_check_detail` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  `check_id` bigint NOT NULL COMMENT '质检ID',
  `item_name` varchar(128) NOT NULL COMMENT '检验项名称',
  `item_result` varchar(20) NOT NULL COMMENT '检验项结果 (PASS/FAIL)',
  `description` varchar(500) DEFAULT NULL COMMENT '描述',
  `attachment` varchar(500) DEFAULT NULL COMMENT '附件路径',
  `del_flag` tinyint(1) DEFAULT '0' COMMENT '删除标记 (0正常 1删除)',
  `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_check_id` (`check_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='质检明细表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_shift`
--

DROP TABLE IF EXISTS `mes_shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_shift` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Shift ID / 班次ID',
  `shift_code` varchar(32) NOT NULL COMMENT 'Shift Code / 班次编码',
  `shift_name` varchar(64) NOT NULL COMMENT 'Shift Name / 班次名称',
  `start_time` time NOT NULL COMMENT 'Start Time / 开始时间',
  `end_time` time NOT NULL COMMENT 'End Time / 结束时间',
  `cross_day` tinyint DEFAULT '0' COMMENT 'Cross Day (0=No,1=Yes) / 是否跨天',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_shift_code` (`shift_code`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Shift / 班次信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_system_config`
--

DROP TABLE IF EXISTS `mes_system_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_system_config` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Config ID / 配置ID',
  `config_key` varchar(128) NOT NULL COMMENT 'Config Key / 配置键',
  `config_value` varchar(1000) DEFAULT NULL COMMENT 'Config Value / 配置值',
  `config_name` varchar(256) DEFAULT NULL COMMENT 'Config Name / 配置名称',
  `config_group` varchar(64) DEFAULT 'SYSTEM' COMMENT 'Config Group / 配置分组',
  `value_type` varchar(16) DEFAULT 'STRING' COMMENT 'Value Type (STRING/NUMBER/BOOLEAN/JSON) / 值类型',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='System Config / 系统参数表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_weight_data`
--

DROP TABLE IF EXISTS `mes_weight_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_weight_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID / 主键ID',
  `device_id` varchar(128) NOT NULL COMMENT 'Device ID / IOT设备标识',
  `line_id` bigint NOT NULL COMMENT 'Production Line ID / 生产线ID',
  `wo_id` bigint DEFAULT NULL COMMENT 'Work Order ID / 关联工单ID',
  `weight` decimal(15,3) DEFAULT NULL COMMENT 'Weight (kg) / 重量(千克)',
  `piece_count` int DEFAULT NULL COMMENT 'Piece Count / 件数',
  `collect_time` datetime NOT NULL COMMENT 'Collect Time / 采集时间',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_wd_line` (`line_id`),
  KEY `idx_wd_wo` (`wo_id`),
  KEY `idx_wd_collect_time` (`collect_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Weight Measurement Data / 称重数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_work_order`
--

DROP TABLE IF EXISTS `mes_work_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_work_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Work Order ID / 工单ID',
  `wo_code` varchar(64) NOT NULL COMMENT 'Work Order Code / 工单编码',
  `order_id` bigint NOT NULL COMMENT 'Production Order ID / 所属订单ID',
  `order_code` varchar(64) DEFAULT NULL COMMENT 'Production Order Code / 所属订单编码',
  `material_id` bigint NOT NULL COMMENT 'Material ID / 物料ID',
  `material_code` varchar(64) DEFAULT NULL COMMENT 'Material Code / 物料编码',
  `material_name` varchar(256) DEFAULT NULL COMMENT 'Material Name / 物料名称',
  `line_id` bigint DEFAULT NULL COMMENT 'Production Line ID / 生产线ID',
  `line_name` varchar(128) DEFAULT NULL COMMENT 'Line Name / 生产线名称',
  `shift_id` bigint DEFAULT NULL COMMENT 'Shift ID / 班次ID',
  `operator_id` bigint DEFAULT NULL COMMENT 'Operator ID / 操作员ID',
  `operator_name` varchar(64) DEFAULT NULL COMMENT 'Operator Name / 操作员名称',
  `planned_qty` decimal(15,2) NOT NULL COMMENT 'Planned Quantity / 计划数量',
  `completed_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Completed Quantity / 完成数量',
  `good_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Good Quantity / 良品数量',
  `defect_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Defect Quantity / 不良数量',
  `unit` varchar(16) DEFAULT 'm' COMMENT 'Unit / 计量单位',
  `total_weight` decimal(15,3) DEFAULT '0.000' COMMENT 'Total Weight (kg) / 总重量(千克)',
  `total_length` decimal(15,2) DEFAULT '0.00' COMMENT 'Total Length (m) / 总长度(米)',
  `planned_start` datetime DEFAULT NULL COMMENT 'Planned Start Time / 计划开始时间',
  `planned_end` datetime DEFAULT NULL COMMENT 'Planned End Time / 计划结束时间',
  `actual_start` datetime DEFAULT NULL COMMENT 'Actual Start Time / 实际开始时间',
  `actual_end` datetime DEFAULT NULL COMMENT 'Actual End Time / 实际结束时间',
  `status` varchar(16) DEFAULT 'CREATED' COMMENT 'Status (CREATED/DISPATCHED/IN_PROGRESS/PAUSED/COMPLETED/CLOSED) / 工单状态',
  `dispatch_time` datetime DEFAULT NULL COMMENT 'Dispatch Time / 派工时间',
  `dispatch_by` varchar(64) DEFAULT NULL COMMENT 'Dispatched By / 派工人',
  `complete_time` datetime DEFAULT NULL COMMENT 'Complete Time / 完工时间',
  `priority` int DEFAULT '0' COMMENT 'Priority (0=Normal,1=High,2=Urgent) / 优先级',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_wo_code` (`wo_code`),
  KEY `idx_wo_order` (`order_id`),
  KEY `idx_wo_line` (`line_id`),
  KEY `idx_wo_status` (`status`),
  KEY `idx_wo_operator` (`operator_id`),
  KEY `idx_wo_actual_start` (`actual_start`),
  KEY `idx_wo_planned_start` (`planned_start`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Work Order (Standard) / 工单表（基础版）';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_work_report`
--

DROP TABLE IF EXISTS `mes_work_report`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_work_report` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Report ID / 报工ID',
  `report_code` varchar(64) NOT NULL COMMENT 'Report Code / 报工编码',
  `wo_id` bigint NOT NULL COMMENT 'Work Order ID / 工单ID',
  `wo_code` varchar(64) DEFAULT NULL COMMENT 'Work Order Code / 工单编码',
  `line_id` bigint DEFAULT NULL COMMENT 'Production Line ID / 生产线ID',
  `shift_id` bigint DEFAULT NULL COMMENT 'Shift ID / 班次ID',
  `operator_id` bigint DEFAULT NULL COMMENT 'Operator ID / 操作员ID',
  `operator_name` varchar(64) DEFAULT NULL COMMENT 'Operator Name / 操作员名称',
  `report_type` varchar(16) DEFAULT 'NORMAL' COMMENT 'Report Type (NORMAL/COMPLETE) / 报工类型',
  `output_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Output Quantity / 产出数量',
  `good_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Good Quantity / 良品数量',
  `defect_qty` decimal(15,2) DEFAULT '0.00' COMMENT 'Defect Quantity / 不良数量',
  `unit` varchar(16) DEFAULT 'm' COMMENT 'Unit / 计量单位',
  `weight` decimal(15,3) DEFAULT '0.000' COMMENT 'Weight (kg) / 重量(千克)',
  `length` decimal(15,2) DEFAULT '0.00' COMMENT 'Length (m) / 长度(米)',
  `data_source` varchar(16) DEFAULT 'MANUAL' COMMENT 'Data Source (MANUAL/IOT/MIXED) / 数据来源',
  `report_time` datetime DEFAULT NULL COMMENT 'Report Time / 报工时间',
  `start_time` datetime DEFAULT NULL COMMENT 'Period Start Time / 本次开始时间',
  `end_time` datetime DEFAULT NULL COMMENT 'Period End Time / 本次结束时间',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_report_code` (`report_code`),
  KEY `idx_wr_wo` (`wo_id`),
  KEY `idx_wr_line` (`line_id`),
  KEY `idx_wr_operator` (`operator_id`),
  KEY `idx_wr_report_time` (`report_time`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Work Report / 报工记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mes_workshop`
--

DROP TABLE IF EXISTS `mes_workshop`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mes_workshop` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'Workshop ID / 车间ID',
  `workshop_code` varchar(64) NOT NULL COMMENT 'Workshop Code / 车间编码',
  `workshop_name` varchar(128) NOT NULL COMMENT 'Workshop Name / 车间名称',
  `workshop_type` varchar(32) DEFAULT NULL COMMENT 'Workshop Type / 车间类型',
  `area` decimal(10,2) DEFAULT NULL COMMENT 'Area (sqm) / 车间面积(平方米)',
  `manager` varchar(64) DEFAULT NULL COMMENT 'Manager / 车间负责人',
  `phone` varchar(32) DEFAULT NULL COMMENT 'Contact Phone / 联系电话',
  `address` varchar(256) DEFAULT NULL COMMENT 'Address / 车间地址',
  `status` tinyint DEFAULT '1' COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
  `sort_order` int DEFAULT '0' COMMENT 'Sort Order / 排序',
  `create_by` varchar(64) DEFAULT NULL COMMENT 'Created By / 创建人',
  `create_time` datetime DEFAULT NULL COMMENT 'Created Time / 创建时间',
  `update_by` varchar(64) DEFAULT NULL COMMENT 'Updated By / 更新人',
  `update_time` datetime DEFAULT NULL COMMENT 'Updated Time / 更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT 'Remark / 备注',
  `del_flag` tinyint DEFAULT '0' COMMENT 'Delete Flag / 删除标记',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ws_code` (`workshop_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Workshop / 车间信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_BLOB_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_BLOB_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_BLOB_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `blob_data` blob COMMENT '存放持久化Trigger对象',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_blob_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `QRTZ_TRIGGERS` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Blob类型的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_CALENDARS`
--

DROP TABLE IF EXISTS `QRTZ_CALENDARS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_CALENDARS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `calendar_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '日历名称',
  `calendar` blob NOT NULL COMMENT '存放持久化calendar对象',
  PRIMARY KEY (`sched_name`,`calendar_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='日历信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_CRON_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_CRON_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_CRON_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `cron_expression` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'cron表达式',
  `time_zone_id` varchar(80) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '时区',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_cron_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `QRTZ_TRIGGERS` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Cron类型的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_FIRED_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_FIRED_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_FIRED_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `entry_id` varchar(95) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度器实例id',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `instance_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度器实例名',
  `fired_time` bigint NOT NULL COMMENT '触发的时间',
  `sched_time` bigint NOT NULL COMMENT '定时器制定的时间',
  `priority` int NOT NULL COMMENT '优先级',
  `state` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '状态',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '任务名称',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '任务组名',
  `is_nonconcurrent` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否并发',
  `requests_recovery` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否接受恢复执行',
  PRIMARY KEY (`sched_name`,`entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='已触发的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_JOB_DETAILS`
--

DROP TABLE IF EXISTS `QRTZ_JOB_DETAILS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_JOB_DETAILS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务组名',
  `description` varchar(250) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '相关介绍',
  `job_class_name` varchar(250) COLLATE utf8mb4_general_ci NOT NULL COMMENT '执行任务类名称',
  `is_durable` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否持久化',
  `is_nonconcurrent` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否并发',
  `is_update_data` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否更新数据',
  `requests_recovery` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否接受恢复执行',
  `job_data` blob COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`,`job_name`,`job_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='任务详细信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_LOCKS`
--

DROP TABLE IF EXISTS `QRTZ_LOCKS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_LOCKS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `lock_name` varchar(40) COLLATE utf8mb4_general_ci NOT NULL COMMENT '悲观锁名称',
  PRIMARY KEY (`sched_name`,`lock_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='存储的悲观锁信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_PAUSED_TRIGGER_GRPS`
--

DROP TABLE IF EXISTS `QRTZ_PAUSED_TRIGGER_GRPS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_PAUSED_TRIGGER_GRPS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  PRIMARY KEY (`sched_name`,`trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='暂停的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_SCHEDULER_STATE`
--

DROP TABLE IF EXISTS `QRTZ_SCHEDULER_STATE`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_SCHEDULER_STATE` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `instance_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '实例名称',
  `last_checkin_time` bigint NOT NULL COMMENT '上次检查时间',
  `checkin_interval` bigint NOT NULL COMMENT '检查间隔时间',
  PRIMARY KEY (`sched_name`,`instance_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='调度器状态表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_SIMPLE_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_SIMPLE_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_SIMPLE_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `repeat_count` bigint NOT NULL COMMENT '重复的次数统计',
  `repeat_interval` bigint NOT NULL COMMENT '重复的间隔时间',
  `times_triggered` bigint NOT NULL COMMENT '已经触发的次数',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_simple_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `QRTZ_TRIGGERS` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='简单触发器的信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_SIMPROP_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_SIMPROP_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_SIMPROP_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `str_prop_1` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第一个参数',
  `str_prop_2` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第二个参数',
  `str_prop_3` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第三个参数',
  `int_prop_1` int DEFAULT NULL COMMENT 'int类型的trigger的第一个参数',
  `int_prop_2` int DEFAULT NULL COMMENT 'int类型的trigger的第二个参数',
  `long_prop_1` bigint DEFAULT NULL COMMENT 'long类型的trigger的第一个参数',
  `long_prop_2` bigint DEFAULT NULL COMMENT 'long类型的trigger的第二个参数',
  `dec_prop_1` decimal(13,4) DEFAULT NULL COMMENT 'decimal类型的trigger的第一个参数',
  `dec_prop_2` decimal(13,4) DEFAULT NULL COMMENT 'decimal类型的trigger的第二个参数',
  `bool_prop_1` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Boolean类型的trigger的第一个参数',
  `bool_prop_2` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Boolean类型的trigger的第二个参数',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_simprop_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `QRTZ_TRIGGERS` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='同步机制的行锁表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `QRTZ_TRIGGERS`
--

DROP TABLE IF EXISTS `QRTZ_TRIGGERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `QRTZ_TRIGGERS` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器的名字',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器所属组的名字',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_job_details表job_name的外键',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_job_details表job_group的外键',
  `description` varchar(250) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '相关介绍',
  `next_fire_time` bigint DEFAULT NULL COMMENT '上一次触发时间（毫秒）',
  `prev_fire_time` bigint DEFAULT NULL COMMENT '下一次触发时间（默认为-1表示不触发）',
  `priority` int DEFAULT NULL COMMENT '优先级',
  `trigger_state` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器状态',
  `trigger_type` varchar(8) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器的类型',
  `start_time` bigint NOT NULL COMMENT '开始时间',
  `end_time` bigint DEFAULT NULL COMMENT '结束时间',
  `calendar_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '日程表名称',
  `misfire_instr` smallint DEFAULT NULL COMMENT '补偿执行的策略',
  `job_data` blob COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  KEY `sched_name` (`sched_name`,`job_name`,`job_group`),
  CONSTRAINT `qrtz_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `job_name`, `job_group`) REFERENCES `QRTZ_JOB_DETAILS` (`sched_name`, `job_name`, `job_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='触发器详细信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_config`
--

DROP TABLE IF EXISTS `sys_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_config` (
  `config_id` int NOT NULL AUTO_INCREMENT COMMENT '参数主键',
  `config_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数名称',
  `config_key` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数键名',
  `config_value` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数键值',
  `config_type` char(1) COLLATE utf8mb4_general_ci DEFAULT 'N' COMMENT '系统内置（Y是 N否）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`config_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='参数配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_dept`
--

DROP TABLE IF EXISTS `sys_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dept` (
  `dept_id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门id',
  `parent_id` bigint DEFAULT '0' COMMENT '父部门id',
  `ancestors` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '祖级列表',
  `dept_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '部门名称',
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  `leader` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '负责人',
  `phone` varchar(11) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '邮箱',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '部门状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`dept_id`)
) ENGINE=InnoDB AUTO_INCREMENT=200 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='部门表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_dict_data`
--

DROP TABLE IF EXISTS `sys_dict_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict_data` (
  `dict_code` bigint NOT NULL AUTO_INCREMENT COMMENT '字典编码',
  `dict_sort` int DEFAULT '0' COMMENT '字典排序',
  `dict_label` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典标签',
  `dict_value` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典键值',
  `dict_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `css_class` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '样式属性（其他样式扩展）',
  `list_class` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '表格回显样式',
  `is_default` char(1) COLLATE utf8mb4_general_ci DEFAULT 'N' COMMENT '是否默认（Y是 N否）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_code`)
) ENGINE=InnoDB AUTO_INCREMENT=131 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_dict_type`
--

DROP TABLE IF EXISTS `sys_dict_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict_type` (
  `dict_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典主键',
  `dict_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典名称',
  `dict_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_id`),
  UNIQUE KEY `dict_type` (`dict_type`)
) ENGINE=InnoDB AUTO_INCREMENT=108 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典类型表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_job`
--

DROP TABLE IF EXISTS `sys_job`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_job` (
  `job_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `job_name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '任务名称',
  `job_group` varchar(64) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'DEFAULT' COMMENT '任务组名',
  `invoke_target` varchar(500) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调用目标字符串',
  `cron_expression` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT 'cron执行表达式',
  `misfire_policy` varchar(20) COLLATE utf8mb4_general_ci DEFAULT '3' COMMENT '计划执行错误策略（1立即执行 2执行一次 3放弃执行）',
  `concurrent` char(1) COLLATE utf8mb4_general_ci DEFAULT '1' COMMENT '是否并发执行（0允许 1禁止）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1暂停）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '备注信息',
  PRIMARY KEY (`job_id`,`job_name`,`job_group`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='定时任务调度表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_job_log`
--

DROP TABLE IF EXISTS `sys_job_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_job_log` (
  `job_log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务日志ID',
  `job_name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务组名',
  `invoke_target` varchar(500) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调用目标字符串',
  `job_message` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '日志信息',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '执行状态（0正常 1失败）',
  `exception_info` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '异常信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`job_log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='定时任务调度日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_logininfor`
--

DROP TABLE IF EXISTS `sys_logininfor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_logininfor` (
  `info_id` bigint NOT NULL AUTO_INCREMENT COMMENT '访问ID',
  `user_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '用户账号',
  `ipaddr` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '登录IP地址',
  `login_location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '登录地点',
  `browser` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '浏览器类型',
  `os` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作系统',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '登录状态（0成功 1失败）',
  `msg` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '提示消息',
  `login_time` datetime DEFAULT NULL COMMENT '访问时间',
  PRIMARY KEY (`info_id`),
  KEY `idx_sys_logininfor_s` (`status`),
  KEY `idx_sys_logininfor_lt` (`login_time`)
) ENGINE=InnoDB AUTO_INCREMENT=175 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统访问记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_menu`
--

DROP TABLE IF EXISTS `sys_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_menu` (
  `menu_id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜单名称',
  `parent_id` bigint DEFAULT '0' COMMENT '父菜单ID',
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  `path` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '路由地址',
  `component` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '组件路径',
  `query` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '路由参数',
  `route_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '路由名称',
  `is_frame` int DEFAULT '1' COMMENT '是否为外链（0是 1否）',
  `is_cache` int DEFAULT '0' COMMENT '是否缓存（0缓存 1不缓存）',
  `menu_type` char(1) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `visible` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '菜单状态（0显示 1隐藏）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '菜单状态（0正常 1停用）',
  `perms` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '权限标识',
  `icon` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '#' COMMENT '菜单图标',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '备注',
  PRIMARY KEY (`menu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2162 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='菜单权限表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_notice`
--

DROP TABLE IF EXISTS `sys_notice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_notice` (
  `notice_id` int NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  `notice_title` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告标题',
  `notice_type` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告类型（1通知 2公告）',
  `notice_content` longblob COMMENT '公告内容',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '公告状态（0正常 1关闭）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`notice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='通知公告表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_oper_log`
--

DROP TABLE IF EXISTS `sys_oper_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_oper_log` (
  `oper_id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志主键',
  `title` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '模块标题',
  `business_type` int DEFAULT '0' COMMENT '业务类型（0其它 1新增 2修改 3删除）',
  `method` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '方法名称',
  `request_method` varchar(10) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求方式',
  `operator_type` int DEFAULT '0' COMMENT '操作类别（0其它 1后台用户 2手机端用户）',
  `oper_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作人员',
  `dept_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '部门名称',
  `oper_url` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求URL',
  `oper_ip` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '主机地址',
  `oper_location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作地点',
  `oper_param` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求参数',
  `json_result` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '返回参数',
  `status` int DEFAULT '0' COMMENT '操作状态（0正常 1异常）',
  `error_msg` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '错误消息',
  `oper_time` datetime DEFAULT NULL COMMENT '操作时间',
  `cost_time` bigint DEFAULT '0' COMMENT '消耗时间',
  PRIMARY KEY (`oper_id`),
  KEY `idx_sys_oper_log_bt` (`business_type`),
  KEY `idx_sys_oper_log_s` (`status`),
  KEY `idx_sys_oper_log_ot` (`oper_time`)
) ENGINE=InnoDB AUTO_INCREMENT=150 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='操作日志记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_post`
--

DROP TABLE IF EXISTS `sys_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_post` (
  `post_id` bigint NOT NULL AUTO_INCREMENT COMMENT '岗位ID',
  `post_code` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '岗位编码',
  `post_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '岗位名称',
  `post_sort` int NOT NULL COMMENT '显示顺序',
  `status` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`post_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='岗位信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_role`
--

DROP TABLE IF EXISTS `sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role` (
  `role_id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色名称',
  `role_key` varchar(100) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色权限字符串',
  `role_sort` int NOT NULL COMMENT '显示顺序',
  `data_scope` char(1) COLLATE utf8mb4_general_ci DEFAULT '1' COMMENT '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限）',
  `menu_check_strictly` tinyint(1) DEFAULT '1' COMMENT '菜单树选择项是否关联显示',
  `dept_check_strictly` tinyint(1) DEFAULT '1' COMMENT '部门树选择项是否关联显示',
  `status` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_role_dept`
--

DROP TABLE IF EXISTS `sys_role_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_dept` (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `dept_id` bigint NOT NULL COMMENT '部门ID',
  PRIMARY KEY (`role_id`,`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色和部门关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_role_menu`
--

DROP TABLE IF EXISTS `sys_role_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_menu` (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`role_id`,`menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色和菜单关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
  `user_id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `dept_id` bigint DEFAULT NULL COMMENT '部门ID',
  `user_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户账号',
  `nick_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户昵称',
  `user_type` varchar(2) COLLATE utf8mb4_general_ci DEFAULT '00' COMMENT '用户类型（00系统用户）',
  `email` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '用户邮箱',
  `phonenumber` varchar(11) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '手机号码',
  `sex` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '用户性别（0男 1女 2未知）',
  `avatar` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '头像地址',
  `password` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '密码',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '账号状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `login_ip` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '最后登录IP',
  `login_date` datetime DEFAULT NULL COMMENT '最后登录时间',
  `pwd_update_date` datetime DEFAULT NULL COMMENT '密码最后更新时间',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_user_post`
--

DROP TABLE IF EXISTS `sys_user_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user_post` (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `post_id` bigint NOT NULL COMMENT '岗位ID',
  PRIMARY KEY (`user_id`,`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户与岗位关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_user_role`
--

DROP TABLE IF EXISTS `sys_user_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user_role` (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`user_id`,`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户和角色关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `v_daily_output`
--

DROP TABLE IF EXISTS `v_daily_output`;
/*!50001 DROP VIEW IF EXISTS `v_daily_output`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_daily_output` AS SELECT 
 1 AS `report_date`,
 1 AS `line_id`,
 1 AS `line_name`,
 1 AS `material_code`,
 1 AS `material_name`,
 1 AS `unit`,
 1 AS `work_order_count`,
 1 AS `total_output`,
 1 AS `total_good`,
 1 AS `total_defect`,
 1 AS `total_weight`,
 1 AS `total_length`,
 1 AS `pass_rate`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_monthly_output`
--

DROP TABLE IF EXISTS `v_monthly_output`;
/*!50001 DROP VIEW IF EXISTS `v_monthly_output`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_monthly_output` AS SELECT 
 1 AS `report_month`,
 1 AS `line_id`,
 1 AS `line_name`,
 1 AS `work_order_count`,
 1 AS `report_count`,
 1 AS `total_output`,
 1 AS `total_good`,
 1 AS `total_defect`,
 1 AS `total_weight`,
 1 AS `total_length`,
 1 AS `pass_rate`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_work_order_status`
--

DROP TABLE IF EXISTS `v_work_order_status`;
/*!50001 DROP VIEW IF EXISTS `v_work_order_status`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_work_order_status` AS SELECT 
 1 AS `wo_id`,
 1 AS `wo_code`,
 1 AS `order_id`,
 1 AS `order_code`,
 1 AS `material_code`,
 1 AS `material_name`,
 1 AS `line_id`,
 1 AS `line_name`,
 1 AS `operator_name`,
 1 AS `planned_qty`,
 1 AS `completed_qty`,
 1 AS `good_qty`,
 1 AS `defect_qty`,
 1 AS `unit`,
 1 AS `total_weight`,
 1 AS `total_length`,
 1 AS `wo_status`,
 1 AS `priority`,
 1 AS `planned_start`,
 1 AS `planned_end`,
 1 AS `actual_start`,
 1 AS `actual_end`,
 1 AS `dispatch_time`,
 1 AS `complete_time`,
 1 AS `completion_rate`,
 1 AS `duration_minutes`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'mes_liansu'
--

--
-- Dumping routines for database 'mes_liansu'
--

--
-- Current Database: `mes_liansu`
--

USE `mes_liansu`;

--
-- Final view structure for view `v_daily_output`
--

/*!50001 DROP VIEW IF EXISTS `v_daily_output`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_daily_output` AS select cast(`wr`.`report_time` as date) AS `report_date`,`wr`.`line_id` AS `line_id`,`pl`.`line_name` AS `line_name`,`wo`.`material_code` AS `material_code`,`wo`.`material_name` AS `material_name`,`wo`.`unit` AS `unit`,count(distinct `wr`.`wo_id`) AS `work_order_count`,sum(`wr`.`output_qty`) AS `total_output`,sum(`wr`.`good_qty`) AS `total_good`,sum(`wr`.`defect_qty`) AS `total_defect`,sum(`wr`.`weight`) AS `total_weight`,sum(`wr`.`length`) AS `total_length`,(case when (sum(`wr`.`output_qty`) > 0) then round(((sum(`wr`.`good_qty`) / sum(`wr`.`output_qty`)) * 100),2) else 0 end) AS `pass_rate` from ((`mes_work_report` `wr` left join `mes_work_order` `wo` on((`wr`.`wo_id` = `wo`.`id`))) left join `mes_production_line` `pl` on((`wr`.`line_id` = `pl`.`id`))) where (`wr`.`del_flag` = 0) group by cast(`wr`.`report_time` as date),`wr`.`line_id`,`pl`.`line_name`,`wo`.`material_code`,`wo`.`material_name`,`wo`.`unit` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_monthly_output`
--

/*!50001 DROP VIEW IF EXISTS `v_monthly_output`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_monthly_output` AS select date_format(`wr`.`report_time`,'%Y-%m') AS `report_month`,`wr`.`line_id` AS `line_id`,`pl`.`line_name` AS `line_name`,count(distinct `wr`.`wo_id`) AS `work_order_count`,count(`wr`.`id`) AS `report_count`,sum(`wr`.`output_qty`) AS `total_output`,sum(`wr`.`good_qty`) AS `total_good`,sum(`wr`.`defect_qty`) AS `total_defect`,sum(`wr`.`weight`) AS `total_weight`,sum(`wr`.`length`) AS `total_length`,(case when (sum(`wr`.`output_qty`) > 0) then round(((sum(`wr`.`good_qty`) / sum(`wr`.`output_qty`)) * 100),2) else 0 end) AS `pass_rate` from (`mes_work_report` `wr` left join `mes_production_line` `pl` on((`wr`.`line_id` = `pl`.`id`))) where (`wr`.`del_flag` = 0) group by date_format(`wr`.`report_time`,'%Y-%m'),`wr`.`line_id`,`pl`.`line_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_work_order_status`
--

/*!50001 DROP VIEW IF EXISTS `v_work_order_status`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_work_order_status` AS select `wo`.`id` AS `wo_id`,`wo`.`wo_code` AS `wo_code`,`wo`.`order_id` AS `order_id`,`po`.`order_code` AS `order_code`,`wo`.`material_code` AS `material_code`,`wo`.`material_name` AS `material_name`,`wo`.`line_id` AS `line_id`,`wo`.`line_name` AS `line_name`,`wo`.`operator_name` AS `operator_name`,`wo`.`planned_qty` AS `planned_qty`,`wo`.`completed_qty` AS `completed_qty`,`wo`.`good_qty` AS `good_qty`,`wo`.`defect_qty` AS `defect_qty`,`wo`.`unit` AS `unit`,`wo`.`total_weight` AS `total_weight`,`wo`.`total_length` AS `total_length`,`wo`.`status` AS `wo_status`,`wo`.`priority` AS `priority`,`wo`.`planned_start` AS `planned_start`,`wo`.`planned_end` AS `planned_end`,`wo`.`actual_start` AS `actual_start`,`wo`.`actual_end` AS `actual_end`,`wo`.`dispatch_time` AS `dispatch_time`,`wo`.`complete_time` AS `complete_time`,(case when (`wo`.`planned_qty` > 0) then round(((`wo`.`completed_qty` / `wo`.`planned_qty`) * 100),2) else 0 end) AS `completion_rate`,timestampdiff(MINUTE,`wo`.`actual_start`,ifnull(`wo`.`actual_end`,now())) AS `duration_minutes` from (`mes_work_order` `wo` left join `mes_production_order` `po` on((`wo`.`order_id` = `po`.`id`))) where (`wo`.`del_flag` = 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-02-13 13:30:38
