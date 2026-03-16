-- ============================================================
-- 称重记录表 (mes_weighing_record)
-- 用途: 管材生产称重管理,支持米重节约率分析
-- 基于参考系统: production_weighing
-- ============================================================

CREATE TABLE mes_weighing_record (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Weighing Record ID / 称重记录ID',
    
    -- 业务编码
    weighing_code           VARCHAR(64)     NOT NULL COMMENT 'Weighing Code / 称重编码',
    
    -- 关联工单
    work_order_id           BIGINT          NOT NULL COMMENT 'Work Order ID / 工单ID',
    work_order_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    
    -- 产线和班次
    line_id                 BIGINT          NOT NULL COMMENT 'Production Line ID / 生产线ID',
    line_code               VARCHAR(64)     COMMENT 'Line Code / 生产线编码',
    line_name               VARCHAR(128)    COMMENT 'Line Name / 生产线名称',
    shift_id                BIGINT          COMMENT 'Shift ID / 班次ID',
    shift_date              DATE            COMMENT 'Shift Date / 当班日期',
    
    -- 物料信息
    material_id             BIGINT          NOT NULL COMMENT 'Material ID / 物料ID',
    material_code           VARCHAR(64)     COMMENT 'Material Code / 物料编码',
    material_name           VARCHAR(128)    COMMENT 'Material Name / 物料名称',
    specification           VARCHAR(256)    COMMENT 'Specification / 规格型号',
    
    -- 🔸框号信息(核心字段)
    frame_number            VARCHAR(64)     COMMENT 'Frame Number / 框号',
    frame_weight            DECIMAL(12,3)   DEFAULT 0 COMMENT 'Frame Weight (kg) / 框重(千克)',
    
    -- 数量和重量
    quantity                DECIMAL(12,2)   DEFAULT 0 COMMENT 'Quantity (pcs/m) / 数量(根/米)',
    gross_weight            DECIMAL(12,3)   NOT NULL COMMENT 'Gross Weight (kg) / 毛重(千克)',
    net_weight              DECIMAL(12,3)   COMMENT 'Net Weight (kg) / 净重(千克)',
    
    -- 🔸米重分析(核心KPI)
    standard_mweight        DECIMAL(10,3)   COMMENT 'Standard Linear Density (kg/m) / 标准米重(千克/米)',
    actual_mweight          DECIMAL(10,3)   COMMENT 'Actual Linear Density (kg/m) / 实际米重(千克/米)',
    saving_weight           DECIMAL(12,3)   COMMENT 'Weight Saved (kg) / 节约重量(千克)',
    saving_rate             DECIMAL(5,2)    COMMENT 'Saving Rate (%) / 米重节约率(%)',
    
    -- 🔸节约情况枚举
    weight_condition        TINYINT         DEFAULT 0 COMMENT 'Weight Condition / 节约情况(0=超重/1=节约/2=超标节约)',
    
    -- 包装相关
    outer_packing           DECIMAL(10,4)   COMMENT 'Outer Packing Weight / 外包装米重',
    consumption_weight      DECIMAL(10,4)   COMMENT 'Fixed Consumption Weight / 包装固定消耗',
    
    -- 操作人员
    operator_id             BIGINT          COMMENT 'Operator ID / 操作员ID',
    operator_name           VARCHAR(64)     COMMENT 'Operator Name / 操作员姓名',
    mechanic_id             BIGINT          COMMENT 'Mechanic ID / 机修工ID',
    mechanic_name           VARCHAR(64)     COMMENT 'Mechanic Name / 机修工姓名',
    
    -- 称重设备
    weighbridge             VARCHAR(128)    COMMENT 'Weighbridge / 地磅编号',
    equipment_id            BIGINT          COMMENT 'Equipment ID / 称重设备ID',
    
    -- 上传状态(ERP集成)
    upload_flag             TINYINT         DEFAULT 0 COMMENT 'Upload Flag (0=No,1=Yes) / 是否上传ERP',
    upload_time             DATETIME        COMMENT 'Upload Time / 上传时间',
    upload_result           VARCHAR(256)    COMMENT 'Upload Result / 上传结果',
    
    -- 称重类型
    weighing_type           VARCHAR(32)     DEFAULT 'NORMAL' COMMENT 'Weighing Type / 称重类型(NORMAL/FINAL/SAMPLE)',
    
    -- 数据来源
    data_source             VARCHAR(32)     DEFAULT 'MANUAL' COMMENT 'Data Source (MANUAL/IOT) / 数据来源',
    
    -- 称重时间
    weighing_time           DATETIME        NOT NULL COMMENT 'Weighing Time / 称重时间',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
    UNIQUE KEY uk_weighing_code (weighing_code),
    KEY idx_work_order (work_order_id),
    KEY idx_line (line_id),
    KEY idx_frame_number (frame_number),
    KEY idx_shift_date (shift_date),
    KEY idx_weighing_time (weighing_time),
    KEY idx_upload_flag (upload_flag),
    KEY idx_weight_condition (weight_condition)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Weighing Record / 称重记录表';

-- ============================================================
-- 字段说明
-- ============================================================

/*
核心业务逻辑:

1. 米重计算公式:
   actual_mweight = net_weight / (quantity * material_length)
   
2. 节约率计算公式:
   saving_rate = (standard_mweight - actual_mweight) / standard_mweight * 100
   
3. 节约情况判定:
   - weight_condition = 0: 超重(actual_mweight > standard_mweight)
   - weight_condition = 1: 正常节约(节约率在允许范围内)
   - weight_condition = 2: 超标节约(节约率超过上限,可能存在质量问题)

4. 关联关系:
   - work_order_id -> mes_work_order.id
   - line_id -> mes_production_line.id
   - material_id -> mes_material.id
   - frame_number -> mes_frame_config.frame_number (获取框重)
   - operator_id -> mes_employee.id
   
5. 与参考系统的映射:
   本表 -> 参考系统 production_weighing
   frame_number -> frame_number
   standard_mweight -> standard_mweight
   actual_mweight -> actual_mweight
   saving_rate -> saving_rate
   weight_condition -> weight_condition
*/

-- ============================================================
-- 初始化数据字典
-- ============================================================

-- 称重类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Weighing Type / 称重类型', 'mes_weighing_type', '0', 'system', NOW(), 'Weighing Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Normal / 正常称重',     'NORMAL',  'mes_weighing_type', '0', 'system', NOW()),
(2, 'Final / 完工称重',      'FINAL',   'mes_weighing_type', '0', 'system', NOW()),
(3, 'Sample / 抽样称重',     'SAMPLE',  'mes_weighing_type', '0', 'system', NOW());

-- 节约情况字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Weight Condition / 节约情况', 'mes_weight_condition', '0', 'system', NOW(), 'Weight Saving Condition');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Overweight / 超重',         '0', 'mes_weight_condition', '0', 'system', NOW()),
(2, 'Normal Saving / 正常节约',   '1', 'mes_weight_condition', '0', 'system', NOW()),
(3, 'Over Saving / 超标节约',     '2', 'mes_weight_condition', '0', 'system', NOW());

-- ============================================================
-- 示例查询
-- ============================================================

-- 查询某工单的所有称重记录
-- SELECT * FROM mes_weighing_record WHERE work_order_id = ? AND del_flag = 0 ORDER BY weighing_time;

-- 查询某产线某天的称重统计
-- SELECT 
--     line_name,
--     shift_date,
--     COUNT(*) AS weighing_count,
--     SUM(quantity) AS total_quantity,
--     SUM(net_weight) AS total_net_weight,
--     AVG(saving_rate) AS avg_saving_rate
-- FROM mes_weighing_record
-- WHERE line_id = ? AND shift_date = ? AND del_flag = 0
-- GROUP BY line_name, shift_date;

-- 查询节约率排名
-- SELECT 
--     operator_name,
--     COUNT(*) AS weighing_count,
--     AVG(saving_rate) AS avg_saving_rate
-- FROM mes_weighing_record
-- WHERE shift_date BETWEEN ? AND ? AND del_flag = 0
-- GROUP BY operator_id, operator_name
-- ORDER BY avg_saving_rate DESC;
