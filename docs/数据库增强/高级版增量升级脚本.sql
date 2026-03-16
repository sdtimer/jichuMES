-- ============================================================
-- 海外挤出MES系统 - 高级版数据库增量升级脚本
-- 版本: Professional Edition V1.0 -> V1.1
-- 日期: 2026-02-10
-- 说明: 在高级版现有基础上增强,借鉴重庆MES参考系统
-- ============================================================
-- 执行前请务必备份数据库！
-- ============================================================

-- ============================================================
-- 1. 物料表增强(高级版已有部分字段,补充缺失字段)
-- ============================================================

-- 检查并添加产品系列字段
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS product_series VARCHAR(64) COMMENT 'Product Series / 产品系列' AFTER category;

-- 检查并添加米重公差上下限字段
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS upper_limit DECIMAL(10,3) COMMENT 'Upper Limit (kg/m) / 米重上限(千克/米)' AFTER unit_weight,
    ADD COLUMN IF NOT EXISTS lower_limit DECIMAL(10,3) COMMENT 'Lower Limit (kg/m) / 米重下限(千克/米)' AFTER upper_limit;

-- 检查并添加标准米重字段(与linear_density语义相同但命名更清晰)
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS standard_meter_weight DECIMAL(10,3) COMMENT 'Standard Linear Density (kg/m) / 标准米重(千克/米)' AFTER lower_limit;

-- 检查并添加包装重量字段
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS packing_weight DECIMAL(10,3) COMMENT 'Packing Weight (kg) / 包装重量(千克)' AFTER standard_meter_weight;

-- 检查并添加物料大类字段
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS material_broad_code VARCHAR(64) COMMENT 'Material Broad Code / 物料大类编码' AFTER material_type,
    ADD COLUMN IF NOT EXISTS material_broad VARCHAR(128) COMMENT 'Material Broad / 物料大类' AFTER material_broad_code;

-- 检查并添加ERP同步字段
ALTER TABLE mes_material
    ADD COLUMN IF NOT EXISTS erp_sync_time DATETIME COMMENT 'ERP Sync Time / ERP同步时间' AFTER remark,
    ADD COLUMN IF NOT EXISTS erp_code VARCHAR(64) COMMENT 'ERP Code / ERP系统物料编码' AFTER erp_sync_time;

-- 添加索引(如果不存在)
ALTER TABLE mes_material
    ADD INDEX IF NOT EXISTS idx_product_series (product_series),
    ADD INDEX IF NOT EXISTS idx_material_broad (material_broad_code);

-- 数据迁移: 将linear_density同步到standard_meter_weight(如果未设置)
UPDATE mes_material
SET standard_meter_weight = linear_density
WHERE linear_density IS NOT NULL AND standard_meter_weight IS NULL;

-- ============================================================
-- 2. 新增称重记录表(高级版特有)
-- ============================================================

CREATE TABLE mes_weighing_record (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Weighing Record ID / 称重记录ID',
    weighing_code           VARCHAR(64)     NOT NULL COMMENT 'Weighing Code / 称重编码',
    work_order_id           BIGINT          NOT NULL COMMENT 'Work Order ID / 工单ID',
    work_order_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    line_id                 BIGINT          NOT NULL COMMENT 'Production Line ID / 生产线ID',
    line_code               VARCHAR(64)     COMMENT 'Line Code / 生产线编码',
    line_name               VARCHAR(128)    COMMENT 'Line Name / 生产线名称',
    shift_id                BIGINT          COMMENT 'Shift ID / 班次ID',
    shift_date              DATE            COMMENT 'Shift Date / 当班日期',
    material_id             BIGINT          NOT NULL COMMENT 'Material ID / 物料ID',
    material_code           VARCHAR(64)     COMMENT 'Material Code / 物料编码',
    material_name           VARCHAR(128)    COMMENT 'Material Name / 物料名称',
    specification           VARCHAR(256)    COMMENT 'Specification / 规格型号',
    -- 🔸高级版特有: 关联模具
    mold_id                 BIGINT          COMMENT 'Mold ID / 模具ID',
    mold_code               VARCHAR(64)     COMMENT 'Mold Code / 模具编码',
    frame_number            VARCHAR(64)     COMMENT 'Frame Number / 框号',
    frame_weight            DECIMAL(12,3)   DEFAULT 0 COMMENT 'Frame Weight (kg) / 框重(千克)',
    quantity                DECIMAL(12,2)   DEFAULT 0 COMMENT 'Quantity / 数量',
    gross_weight            DECIMAL(12,3)   NOT NULL COMMENT 'Gross Weight (kg) / 毛重(千克)',
    net_weight              DECIMAL(12,3)   COMMENT 'Net Weight (kg) / 净重(千克)',
    standard_mweight        DECIMAL(10,3)   COMMENT 'Standard Linear Density (kg/m) / 标准米重',
    actual_mweight          DECIMAL(10,3)   COMMENT 'Actual Linear Density (kg/m) / 实际米重',
    saving_weight           DECIMAL(12,3)   COMMENT 'Weight Saved (kg) / 节约重量',
    saving_rate             DECIMAL(5,2)    COMMENT 'Saving Rate (%) / 米重节约率(%)',
    weight_condition        TINYINT         DEFAULT 0 COMMENT 'Weight Condition / 节约情况(0=超重/1=节约/2=超标节约)',
    outer_packing           DECIMAL(10,4)   COMMENT 'Outer Packing Weight / 外包装米重',
    consumption_weight      DECIMAL(10,4)   COMMENT 'Fixed Consumption Weight / 包装固定消耗',
    operator_id             BIGINT          COMMENT 'Operator ID / 操作员ID',
    operator_name           VARCHAR(64)     COMMENT 'Operator Name / 操作员姓名',
    mechanic_id             BIGINT          COMMENT 'Mechanic ID / 机修工ID',
    mechanic_name           VARCHAR(64)     COMMENT 'Mechanic Name / 机修工姓名',
    weighbridge             VARCHAR(128)    COMMENT 'Weighbridge / 地磅编号',
    equipment_id            BIGINT          COMMENT 'Equipment ID / 称重设备ID',
    upload_flag             TINYINT         DEFAULT 0 COMMENT 'Upload Flag (0=No,1=Yes) / 是否上传ERP',
    upload_time             DATETIME        COMMENT 'Upload Time / 上传时间',
    upload_result           VARCHAR(256)    COMMENT 'Upload Result / 上传结果',
    weighing_type           VARCHAR(32)     DEFAULT 'NORMAL' COMMENT 'Weighing Type / 称重类型',
    data_source             VARCHAR(32)     DEFAULT 'MANUAL' COMMENT 'Data Source / 数据来源',
    weighing_time           DATETIME        NOT NULL COMMENT 'Weighing Time / 称重时间',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_weighing_code (weighing_code),
    KEY idx_work_order (work_order_id),
    KEY idx_line (line_id),
    KEY idx_mold (mold_id),
    KEY idx_frame_number (frame_number),
    KEY idx_shift_date (shift_date),
    KEY idx_weighing_time (weighing_time),
    KEY idx_upload_flag (upload_flag),
    KEY idx_weight_condition (weight_condition)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Weighing Record / 称重记录表';

-- ============================================================
-- 3. 新增装框配置表
-- ============================================================

CREATE TABLE mes_frame_config (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Frame Config ID / 装框配置ID',
    frame_number            VARCHAR(64)     NOT NULL COMMENT 'Frame Number / 框号',
    frame_weight            DECIMAL(10,2)   NOT NULL COMMENT 'Frame Weight (kg) / 框重(千克)',
    frame_type              VARCHAR(32)     DEFAULT 'STANDARD' COMMENT 'Frame Type / 框类型',
    workshop_id             BIGINT          COMMENT 'Workshop ID / 所属车间ID',
    workshop_name           VARCHAR(128)    COMMENT 'Workshop Name / 车间名称',
    spec_config             JSON            COMMENT 'Specification Config (JSON) / 规格装框配置',
    frame_length            DECIMAL(10,2)   COMMENT 'Frame Length (cm) / 框长(厘米)',
    frame_width             DECIMAL(10,2)   COMMENT 'Frame Width (cm) / 框宽(厘米)',
    frame_height            DECIMAL(10,2)   COMMENT 'Frame Height (cm) / 框高(厘米)',
    frame_status            VARCHAR(32)     DEFAULT 'AVAILABLE' COMMENT 'Frame Status / 框状态',
    current_location        VARCHAR(128)    COMMENT 'Current Location / 当前位置',
    use_count               INT             DEFAULT 0 COMMENT 'Use Count / 使用次数',
    last_use_time           DATETIME        COMMENT 'Last Use Time / 最后使用时间',
    purchase_date           DATE            COMMENT 'Purchase Date / 采购日期',
    supplier                VARCHAR(128)    COMMENT 'Supplier / 供应商',
    purchase_price          DECIMAL(10,2)   COMMENT 'Purchase Price / 采购价格',
    last_maintenance_time   DATETIME        COMMENT 'Last Maintenance Time / 最后维护时间',
    next_maintenance_time   DATETIME        COMMENT 'Next Maintenance Time / 下次维护时间',
    status                  TINYINT         DEFAULT 1 COMMENT 'Status / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_frame_number (frame_number),
    KEY idx_workshop (workshop_id),
    KEY idx_frame_status (frame_status),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Frame Configuration / 装框配置表';

-- ============================================================
-- 4. 新增采集点配置表
-- ============================================================

CREATE TABLE mes_collection_point (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Collection Point ID / 采集点ID',
    point_code              VARCHAR(64)     NOT NULL COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    NOT NULL COMMENT 'Point Name / 采集点名称',
    point_tag               VARCHAR(128)    COMMENT 'Point Tag / 采集点标识(PLC Tag)',
    point_type              VARCHAR(32)     NOT NULL COMMENT 'Point Type / 采集点类型',
    data_type               VARCHAR(32)     NOT NULL COMMENT 'Data Type / 数据类型',
    data_type_name          VARCHAR(128)    COMMENT 'Data Type Name / 数据类型名称',
    data_format             VARCHAR(32)     DEFAULT 'DECIMAL' COMMENT 'Data Format / 数据格式',
    data_unit               VARCHAR(16)     COMMENT 'Data Unit / 数据单位',
    data_address            VARCHAR(64)     COMMENT 'Data Address / 数据地址',
    min_value               DECIMAL(12,3)   COMMENT 'Min Value / 最小值',
    max_value               DECIMAL(12,3)   COMMENT 'Max Value / 最大值',
    alarm_lower_limit       DECIMAL(12,3)   COMMENT 'Alarm Lower Limit / 报警下限',
    alarm_upper_limit       DECIMAL(12,3)   COMMENT 'Alarm Upper Limit / 报警上限',
    collection_frequency    INT             DEFAULT 5 COMMENT 'Collection Frequency (seconds) / 采集频率(秒)',
    gain_coefficient        DECIMAL(10,4)   DEFAULT 1.0000 COMMENT 'Gain Coefficient / 放大系数',
    offset_value            DECIMAL(10,4)   DEFAULT 0.0000 COMMENT 'Offset Value / 偏移量',
    calculation_formula     VARCHAR(256)    COMMENT 'Calculation Formula / 计算公式',
    protocol_type           VARCHAR(32)     DEFAULT 'MODBUS' COMMENT 'Protocol Type / 通讯协议',
    equipment_id            BIGINT          COMMENT 'Equipment ID / 关联设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    point_group             VARCHAR(64)     COMMENT 'Point Group / 采集点分组',
    alarm_enable            TINYINT         DEFAULT 0 COMMENT 'Alarm Enable / 是否启用报警',
    history_enable          TINYINT         DEFAULT 1 COMMENT 'History Enable / 是否记录历史',
    retention_days          INT             DEFAULT 90 COMMENT 'Data Retention Days / 数据保留天数',
    status                  TINYINT         DEFAULT 1 COMMENT 'Status / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_point_code (point_code),
    KEY idx_point_tag (point_tag),
    KEY idx_data_type (data_type),
    KEY idx_equipment (equipment_id),
    KEY idx_status (status),
    KEY idx_point_group (point_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Collection Point Configuration / 采集点配置表';

-- ============================================================
-- 5. 新增设备采集点关联表
-- ============================================================

CREATE TABLE mes_equipment_point (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Mapping ID / 关联ID',
    equipment_id            BIGINT          NOT NULL COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    point_id                BIGINT          NOT NULL COMMENT 'Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    min_value               DECIMAL(12,3)   COMMENT 'Equipment Specific Min Value / 设备特定最小值',
    max_value               DECIMAL(12,3)   COMMENT 'Equipment Specific Max Value / 设备特定最大值',
    alarm_lower_limit       DECIMAL(12,3)   COMMENT 'Equipment Specific Alarm Lower / 设备特定报警下限',
    alarm_upper_limit       DECIMAL(12,3)   COMMENT 'Equipment Specific Alarm Upper / 设备特定报警上限',
    status                  TINYINT         DEFAULT 1 COMMENT 'Status / 状态',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    KEY idx_equipment (equipment_id),
    KEY idx_point (point_id),
    UNIQUE KEY uk_equipment_point (equipment_id, point_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Equipment Point Mapping / 设备采集点关联表';

-- ============================================================
-- 6. 新增报警规则表
-- ============================================================

CREATE TABLE mes_alarm_rule (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Alarm Rule ID / 报警规则ID',
    rule_code               VARCHAR(64)     NOT NULL COMMENT 'Rule Code / 规则编码',
    rule_name               VARCHAR(128)    NOT NULL COMMENT 'Rule Name / 规则名称',
    rule_desc               VARCHAR(500)    COMMENT 'Rule Description / 规则描述',
    alarm_type              VARCHAR(32)     NOT NULL COMMENT 'Alarm Type / 报警类型',
    alarm_level             VARCHAR(32)     DEFAULT 'MEDIUM' COMMENT 'Alarm Level / 报警级别',
    point_id                BIGINT          NOT NULL COMMENT 'Collection Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    COMMENT 'Point Name / 采集点名称',
    equipment_id            BIGINT          COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    equipment_name          VARCHAR(128)    COMMENT 'Equipment Name / 设备名称',
    line_id                 BIGINT          COMMENT 'Production Line ID / 生产线ID',
    threshold_value         DECIMAL(12,3)   COMMENT 'Threshold Value / 阈值',
    comparison_operator     VARCHAR(16)     COMMENT 'Comparison Operator / 比较运算符',
    range_min               DECIMAL(12,3)   COMMENT 'Range Min Value / 范围最小值',
    range_max               DECIMAL(12,3)   COMMENT 'Range Max Value / 范围最大值',
    reference_value         DECIMAL(12,3)   COMMENT 'Reference Value / 参考值',
    deviation_value         DECIMAL(12,3)   COMMENT 'Allowed Deviation / 允许偏差值',
    deviation_percent       DECIMAL(5,2)    COMMENT 'Allowed Deviation (%) / 允许偏差百分比',
    current_range_limit     DECIMAL(12,3)   COMMENT 'Current Range Limit / 电流极差限值',
    current_sample_time     INT             COMMENT 'Current Sample Time (seconds) / 电流样本时间(秒)',
    torque_upper_limit      DECIMAL(12,3)   COMMENT 'Torque Upper Limit / 扭矩上限',
    torque_lower_limit      DECIMAL(12,3)   COMMENT 'Torque Lower Limit / 扭矩下限',
    alarm_duration          INT             DEFAULT 0 COMMENT 'Alarm Duration (seconds) / 报警持续时长(秒)',
    alarm_interval          INT             DEFAULT 300 COMMENT 'Alarm Interval (seconds) / 报警间隔时长(秒)',
    auto_handle             TINYINT         DEFAULT 0 COMMENT 'Auto Handle / 是否自动处理',
    handle_script           TEXT            COMMENT 'Handle Script / 自动处理脚本',
    notify_enable           TINYINT         DEFAULT 1 COMMENT 'Notify Enable / 是否启用通知',
    notify_type             VARCHAR(64)     DEFAULT 'EMAIL,SMS' COMMENT 'Notify Type / 通知方式',
    notify_users            VARCHAR(500)    COMMENT 'Notify Users / 通知人员',
    effective_start_time    TIME            COMMENT 'Effective Start Time / 生效开始时间',
    effective_end_time      TIME            COMMENT 'Effective End Time / 生效结束时间',
    workday_only            TINYINT         DEFAULT 0 COMMENT 'Workday Only / 是否仅工作日生效',
    status                  TINYINT         DEFAULT 1 COMMENT 'Status / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_rule_code (rule_code),
    KEY idx_point (point_id),
    KEY idx_equipment (equipment_id),
    KEY idx_line (line_id),
    KEY idx_alarm_type (alarm_type),
    KEY idx_alarm_level (alarm_level),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Alarm Rule / 报警规则表';

-- ============================================================
-- 7. 新增报警记录表
-- ============================================================

CREATE TABLE mes_alarm_record (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Alarm Record ID / 报警记录ID',
    alarm_code              VARCHAR(64)     NOT NULL COMMENT 'Alarm Code / 报警编码',
    alarm_rule_id           BIGINT          NOT NULL COMMENT 'Alarm Rule ID / 报警规则ID',
    rule_code               VARCHAR(64)     COMMENT 'Rule Code / 规则编码',
    rule_name               VARCHAR(128)    COMMENT 'Rule Name / 规则名称',
    alarm_type              VARCHAR(32)     COMMENT 'Alarm Type / 报警类型',
    alarm_level             VARCHAR(32)     COMMENT 'Alarm Level / 报警级别',
    alarm_title             VARCHAR(256)    NOT NULL COMMENT 'Alarm Title / 报警标题',
    alarm_message           TEXT            COMMENT 'Alarm Message / 报警消息',
    point_id                BIGINT          COMMENT 'Collection Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    COMMENT 'Point Name / 采集点名称',
    equipment_id            BIGINT          COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    equipment_name          VARCHAR(128)    COMMENT 'Equipment Name / 设备名称',
    line_id                 BIGINT          COMMENT 'Production Line ID / 生产线ID',
    work_order_id           BIGINT          COMMENT 'Work Order ID / 工单ID',
    work_order_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    iot_data_id             BIGINT          COMMENT 'IOT Data ID / 触发报警的IOT数据ID',
    alarm_value             DECIMAL(12,3)   COMMENT 'Alarm Value / 报警时的数据值',
    threshold_value         DECIMAL(12,3)   COMMENT 'Threshold Value / 阈值',
    deviation_value         DECIMAL(12,3)   COMMENT 'Deviation Value / 偏差值',
    happen_time             DATETIME        NOT NULL COMMENT 'Alarm Happen Time / 报警发生时间',
    alarm_start_time        DATETIME        COMMENT 'Alarm Start Time / 报警开始时间',
    alarm_end_time          DATETIME        COMMENT 'Alarm End Time / 报警结束时间',
    alarm_duration          INT             COMMENT 'Alarm Duration (seconds) / 报警持续时长(秒)',
    alarm_status            VARCHAR(32)     DEFAULT 'ACTIVE' COMMENT 'Alarm Status / 报警状态',
    is_handled              TINYINT         DEFAULT 0 COMMENT 'Is Handled / 是否已处理',
    handler_id              BIGINT          COMMENT 'Handler ID / 处理人ID',
    handler_name            VARCHAR(64)     COMMENT 'Handler Name / 处理人姓名',
    handle_time             DATETIME        COMMENT 'Handle Time / 处理时间',
    handle_result           TEXT            COMMENT 'Handle Result / 处理结果',
    handle_method           VARCHAR(128)    COMMENT 'Handle Method / 处理方法',
    is_acknowledged         TINYINT         DEFAULT 0 COMMENT 'Is Acknowledged / 是否已确认',
    acknowledged_by         BIGINT          COMMENT 'Acknowledged By ID / 确认人ID',
    acknowledged_name       VARCHAR(64)     COMMENT 'Acknowledged Name / 确认人姓名',
    acknowledged_time       DATETIME        COMMENT 'Acknowledged Time / 确认时间',
    is_notified             TINYINT         DEFAULT 0 COMMENT 'Is Notified / 是否已通知',
    notified_users          VARCHAR(500)    COMMENT 'Notified Users / 已通知人员',
    notify_time             DATETIME        COMMENT 'Notify Time / 通知时间',
    exception_id            BIGINT          COMMENT 'Exception ID / 关联异常ID',
    exception_code          VARCHAR(64)     COMMENT 'Exception Code / 异常编码',
    severity_score          INT             COMMENT 'Severity Score (0-100) / 严重程度评分',
    attachment              VARCHAR(500)    COMMENT 'Attachment Path / 附件路径',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_alarm_code (alarm_code),
    KEY idx_alarm_rule (alarm_rule_id),
    KEY idx_point (point_id),
    KEY idx_equipment (equipment_id),
    KEY idx_line (line_id),
    KEY idx_work_order (work_order_id),
    KEY idx_happen_time (happen_time),
    KEY idx_alarm_status (alarm_status),
    KEY idx_is_handled (is_handled),
    KEY idx_alarm_level (alarm_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Alarm Record / 报警记录表';

-- ============================================================
-- 8. 增强异常表(增加报警关联字段)
-- ============================================================

ALTER TABLE mes_exception
    ADD COLUMN IF NOT EXISTS alarm_record_id BIGINT COMMENT 'Alarm Record ID / 关联报警记录ID' AFTER downtime_id,
    ADD COLUMN IF NOT EXISTS alarm_code VARCHAR(64) COMMENT 'Alarm Code / 报警编码' AFTER alarm_record_id;

ALTER TABLE mes_exception
    ADD INDEX IF NOT EXISTS idx_alarm_record (alarm_record_id);

-- ============================================================
-- 9. 更新系统配置
-- ============================================================

-- 更新版本信息
UPDATE mes_system_config SET config_value = 'Professional V1.1' WHERE config_key = 'mes.edition';

-- 新增配置项
INSERT INTO mes_system_config (config_key, config_value, config_type, config_group, config_desc, is_system, create_time) VALUES
-- 称重管理配置
('weighing.auto_calc_saving_rate',  'true',   'BOOLEAN', 'WEIGHING', '自动计算节约率', 0, NOW()),
('weighing.tolerance_percent',      '2.5',    'NUMBER',  'WEIGHING', '默认公差百分比', 0, NOW()),

-- 报警配置
('alarm.enable',                    'true',   'BOOLEAN', 'ALARM', '启用报警', 0, NOW()),
('alarm.default_interval',          '300',    'NUMBER',  'ALARM', '默认报警间隔(秒)', 0, NOW()),
('alarm.auto_create_exception',     'true',   'BOOLEAN', 'ALARM', 'CRITICAL级别报警自动创建异常', 0, NOW())
ON DUPLICATE KEY UPDATE config_value = VALUES(config_value);

-- ============================================================
-- 10. 初始化数据字典(同基础版)
-- ============================================================

-- 产品系列字典
INSERT IGNORE INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Product Series / 产品系列', 'mes_product_series', '0', 'system', NOW(), 'Product Series');

INSERT IGNORE INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'PE Pipe / PE管材',     'PE_PIPE',     'mes_product_series', '0', 'system', NOW()),
(2, 'PVC Pipe / PVC管材',   'PVC_PIPE',    'mes_product_series', '0', 'system', NOW()),
(3, 'PPR Pipe / PPR管材',   'PPR_PIPE',    'mes_product_series', '0', 'system', NOW());

-- 称重类型字典
INSERT IGNORE INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Weighing Type / 称重类型', 'mes_weighing_type', '0', 'system', NOW(), 'Weighing Type');

INSERT IGNORE INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Normal / 正常称重',     'NORMAL',  'mes_weighing_type', '0', 'system', NOW()),
(2, 'Final / 完工称重',      'FINAL',   'mes_weighing_type', '0', 'system', NOW());

-- 报警级别字典
INSERT IGNORE INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Alarm Level / 报警级别', 'mes_alarm_level', '0', 'system', NOW(), 'Alarm Level');

INSERT IGNORE INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Info / 信息',      'INFO',     'mes_alarm_level', '0', 'system', NOW()),
(2, 'Low / 低',         'LOW',      'mes_alarm_level', '0', 'system', NOW()),
(3, 'Medium / 中',      'MEDIUM',   'mes_alarm_level', '0', 'system', NOW()),
(4, 'High / 高',        'HIGH',     'mes_alarm_level', '0', 'system', NOW()),
(5, 'Critical / 严重',  'CRITICAL', 'mes_alarm_level', '0', 'system', NOW());

-- ============================================================
-- 升级完成！
-- ============================================================
-- 高级版特别说明:
-- 1. 称重记录表增加了mold_id关联模具
-- 2. 异常表增加了报警关联字段
-- 3. 物料表的linear_density数据已同步到standard_meter_weight
-- 4. 所有新增表支持高级版的完整功能
-- ============================================================
-- 验证步骤:
-- 1. 检查所有表是否创建成功
-- 2. 检查物料表字段是否添加成功
-- 3. 检查数据字典是否初始化
-- 4. 验证linear_density到standard_meter_weight的数据迁移
-- 5. 应用重启后测试新功能
-- ============================================================
