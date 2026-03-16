-- ============================================================
-- 采集点配置表 (mes_collection_point)
-- 用途: 定义IOT数据采集点元数据,支持灵活的采集点管理和阈值配置
-- 基于参考系统: collection_point
-- ============================================================

CREATE TABLE mes_collection_point (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Collection Point ID / 采集点ID',
    
    -- 采集点标识
    point_code              VARCHAR(64)     NOT NULL COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    NOT NULL COMMENT 'Point Name / 采集点名称',
    point_tag               VARCHAR(128)    COMMENT 'Point Tag / 采集点标识(PLC Tag)',
    
    -- 🔸采集点类型
    point_type              VARCHAR(32)     NOT NULL COMMENT 'Point Type / 采集点类型(SENSOR传感器/PLC可编程控制器/DCS分布式控制/SCADA数采)',
    
    -- 🔸数据类型
    data_type               VARCHAR(32)     NOT NULL COMMENT 'Data Type / 数据类型(LENGTH/WEIGHT/TEMPERATURE/PRESSURE/SPEED/CURRENT/VOLTAGE/STATUS)',
    data_type_name          VARCHAR(128)    COMMENT 'Data Type Name / 数据类型名称',
    
    -- 数据格式
    data_format             VARCHAR(32)     DEFAULT 'DECIMAL' COMMENT 'Data Format / 数据格式(INT/DECIMAL/BOOLEAN/STRING)',
    data_unit               VARCHAR(16)     COMMENT 'Data Unit / 数据单位(m/kg/℃/MPa/r/min/A/V)',
    
    -- 🔸PLC地址
    data_address            VARCHAR(64)     COMMENT 'Data Address / 数据地址(如D100/M10.0)',
    
    -- 🔸阈值配置
    min_value               DECIMAL(12,3)   COMMENT 'Min Value / 最小值(下限)',
    max_value               DECIMAL(12,3)   COMMENT 'Max Value / 最大值(上限)',
    alarm_lower_limit       DECIMAL(12,3)   COMMENT 'Alarm Lower Limit / 报警下限',
    alarm_upper_limit       DECIMAL(12,3)   COMMENT 'Alarm Upper Limit / 报警上限',
    
    -- 🔸采集频率
    collection_frequency    INT             DEFAULT 5 COMMENT 'Collection Frequency (seconds) / 采集频率(秒)',
    
    -- 🔸放大系数
    gain_coefficient        DECIMAL(10,4)   DEFAULT 1.0000 COMMENT 'Gain Coefficient / 放大系数',
    offset_value            DECIMAL(10,4)   DEFAULT 0.0000 COMMENT 'Offset Value / 偏移量',
    
    -- 计算公式(可选)
    calculation_formula     VARCHAR(256)    COMMENT 'Calculation Formula / 计算公式(如: value * gain + offset)',
    
    -- 通讯协议
    protocol_type           VARCHAR(32)     DEFAULT 'MODBUS' COMMENT 'Protocol Type / 通讯协议(MODBUS/OPCUA/MQTT/HTTP)',
    
    -- 设备关联(可选,如果采集点直接关联设备)
    equipment_id            BIGINT          COMMENT 'Equipment ID / 关联设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    
    -- 分组
    point_group             VARCHAR(64)     COMMENT 'Point Group / 采集点分组',
    
    -- 是否启用报警
    alarm_enable            TINYINT         DEFAULT 0 COMMENT 'Alarm Enable (0=No,1=Yes) / 是否启用报警',
    
    -- 是否记录历史
    history_enable          TINYINT         DEFAULT 1 COMMENT 'History Enable (0=No,1=Yes) / 是否记录历史',
    
    -- 数据保留天数
    retention_days          INT             DEFAULT 90 COMMENT 'Data Retention Days / 数据保留天数',
    
    -- 状态
    status                  TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
    UNIQUE KEY uk_point_code (point_code),
    KEY idx_point_tag (point_tag),
    KEY idx_data_type (data_type),
    KEY idx_equipment (equipment_id),
    KEY idx_status (status),
    KEY idx_point_group (point_group)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Collection Point Configuration / 采集点配置表';

-- ============================================================
-- 采集点模板表 (可选)
-- ============================================================

CREATE TABLE mes_collection_point_template (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Template ID / 模板ID',
    
    -- 模板信息
    template_code           VARCHAR(64)     NOT NULL COMMENT 'Template Code / 模板编码',
    template_name           VARCHAR(128)    NOT NULL COMMENT 'Template Name / 模板名称',
    
    -- 适用设备类型
    equipment_type          VARCHAR(32)     COMMENT 'Equipment Type / 适用设备类型',
    
    -- 模板描述
    template_desc           VARCHAR(500)    COMMENT 'Template Description / 模板描述',
    
    -- 状态
    status                  TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
    UNIQUE KEY uk_template_code (template_code),
    KEY idx_equipment_type (equipment_type)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Collection Point Template / 采集点模板表';

-- ============================================================
-- 采集点模板明细表
-- ============================================================

CREATE TABLE mes_collection_point_template_detail (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Detail ID / 明细ID',
    
    -- 关联模板
    template_id             BIGINT          NOT NULL COMMENT 'Template ID / 模板ID',
    
    -- 关联采集点
    point_id                BIGINT          NOT NULL COMMENT 'Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    
    -- 排序
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    
    -- 索引
    KEY idx_template (template_id),
    KEY idx_point (point_id),
    UNIQUE KEY uk_template_point (template_id, point_id)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Collection Point Template Detail / 采集点模板明细表';

-- ============================================================
-- 设备采集点关联表 (多对多)
-- ============================================================

CREATE TABLE mes_equipment_point (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Mapping ID / 关联ID',
    
    -- 设备信息
    equipment_id            BIGINT          NOT NULL COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    
    -- 采集点信息
    point_id                BIGINT          NOT NULL COMMENT 'Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    
    -- 设备特定配置(覆盖采集点默认配置)
    min_value               DECIMAL(12,3)   COMMENT 'Equipment Specific Min Value / 设备特定最小值',
    max_value               DECIMAL(12,3)   COMMENT 'Equipment Specific Max Value / 设备特定最大值',
    alarm_lower_limit       DECIMAL(12,3)   COMMENT 'Equipment Specific Alarm Lower / 设备特定报警下限',
    alarm_upper_limit       DECIMAL(12,3)   COMMENT 'Equipment Specific Alarm Upper / 设备特定报警上限',
    
    -- 状态
    status                  TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
    KEY idx_equipment (equipment_id),
    KEY idx_point (point_id),
    UNIQUE KEY uk_equipment_point (equipment_id, point_id)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Equipment Point Mapping / 设备采集点关联表';

-- ============================================================
-- 字段说明
-- ============================================================

/*
核心业务逻辑:

1. 采集点配置表用途:
   - 定义采集点元数据(tag/地址/类型/单位)
   - 配置采集频率和阈值
   - 支持报警规则关联
   - 管理数据保留策略

2. 数据采集流程:
   a) IOT网关按采集点配置读取PLC数据
   b) 应用gain_coefficient和offset_value进行数据转换
   c) 与阈值比对,触发报警规则
   d) 存储到mes_iot_data表

3. 采集点模板:
   - 预定义常用设备的采集点配置
   - 新增设备时快速应用模板
   - 提高配置效率和一致性

4. 设备采集点关联:
   - 多对多关系,一个设备关联多个采集点
   - 一个采集点可被多个设备使用
   - 支持设备级别的参数覆盖

5. 与参考系统的映射:
   mes_collection_point -> collection_point
   point_tag -> tag
   data_address -> data_address
   collection_frequency -> frequency
   gain_coefficient -> gain
   mes_equipment_point -> equipment_point_detail
*/

-- ============================================================
-- 初始化示例数据
-- ============================================================

-- 示例1: 计米器采集点
INSERT INTO mes_collection_point (
    point_code, point_name, point_tag, point_type, data_type, data_unit,
    data_address, collection_frequency, status, create_by, create_time
) VALUES (
    'POINT_LENGTH_001', '1号线计米器', 'PLC1.LENGTH', 'PLC', 'LENGTH', 'm',
    'D100', 1, 1, 'system', NOW()
);

-- 示例2: 称重传感器采集点
INSERT INTO mes_collection_point (
    point_code, point_name, point_tag, point_type, data_type, data_unit,
    data_address, min_value, max_value, collection_frequency, gain_coefficient,
    status, create_by, create_time
) VALUES (
    'POINT_WEIGHT_001', '1号线电子秤', 'PLC1.WEIGHT', 'SENSOR', 'WEIGHT', 'kg',
    'D200', 0, 5000, 2, 0.01, 1, 'system', NOW()
);

-- 示例3: 温度采集点(带报警阈值)
INSERT INTO mes_collection_point (
    point_code, point_name, point_tag, point_type, data_type, data_unit,
    data_address, min_value, max_value, alarm_lower_limit, alarm_upper_limit,
    collection_frequency, alarm_enable, status, create_by, create_time
) VALUES (
    'POINT_TEMP_001', '挤出机1区温度', 'PLC1.TEMP_ZONE1', 'PLC', 'TEMPERATURE', '℃',
    'D300', 0, 300, 150, 230, 5, 1, 1, 'system', NOW()
);

-- 示例4: 螺杆转速采集点
INSERT INTO mes_collection_point (
    point_code, point_name, point_tag, point_type, data_type, data_unit,
    data_address, min_value, max_value, alarm_lower_limit, alarm_upper_limit,
    collection_frequency, alarm_enable, status, create_by, create_time
) VALUES (
    'POINT_SPEED_001', '螺杆转速', 'PLC1.SCREW_SPEED', 'PLC', 'SPEED', 'r/min',
    'D400', 0, 200, 20, 180, 2, 1, 1, 'system', NOW()
);

-- ============================================================
-- 数据字典
-- ============================================================

-- 采集点类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Collection Point Type / 采集点类型', 'mes_point_type', '0', 'system', NOW(), 'Collection Point Type');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Sensor / 传感器',                'SENSOR',  'mes_point_type', '0', 'system', NOW()),
(2, 'PLC / 可编程控制器',             'PLC',     'mes_point_type', '0', 'system', NOW()),
(3, 'DCS / 分布式控制',               'DCS',     'mes_point_type', '0', 'system', NOW()),
(4, 'SCADA / 数据采集',               'SCADA',   'mes_point_type', '0', 'system', NOW());

-- 数据类型字典(扩展版)
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('IOT Data Type Extended / IOT数据类型(扩展)', 'mes_iot_data_type_ext', '0', 'system', NOW(), 'Extended IOT Data Types');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1,  'Length / 计米',              'LENGTH',       'mes_iot_data_type_ext', '0', 'system', NOW()),
(2,  'Weight / 称重',              'WEIGHT',       'mes_iot_data_type_ext', '0', 'system', NOW()),
(3,  'Temperature / 温度',         'TEMPERATURE',  'mes_iot_data_type_ext', '0', 'system', NOW()),
(4,  'Pressure / 压力',            'PRESSURE',     'mes_iot_data_type_ext', '0', 'system', NOW()),
(5,  'Speed / 速度',               'SPEED',        'mes_iot_data_type_ext', '0', 'system', NOW()),
(6,  'Current / 电流',             'CURRENT',      'mes_iot_data_type_ext', '0', 'system', NOW()),
(7,  'Voltage / 电压',             'VOLTAGE',      'mes_iot_data_type_ext', '0', 'system', NOW()),
(8,  'Status / 状态',              'STATUS',       'mes_iot_data_type_ext', '0', 'system', NOW()),
(9,  'Torque / 扭矩',              'TORQUE',       'mes_iot_data_type_ext', '0', 'system', NOW()),
(10, 'Flow / 流量',                'FLOW',         'mes_iot_data_type_ext', '0', 'system', NOW());

-- 通讯协议字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Protocol Type / 通讯协议', 'mes_protocol_type', '0', 'system', NOW(), 'Communication Protocol Types');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'MODBUS',  'MODBUS',  'mes_protocol_type', '0', 'system', NOW()),
(2, 'OPC UA',  'OPCUA',   'mes_protocol_type', '0', 'system', NOW()),
(3, 'MQTT',    'MQTT',    'mes_protocol_type', '0', 'system', NOW()),
(4, 'HTTP',    'HTTP',    'mes_protocol_type', '0', 'system', NOW()),
(5, 'TCP/IP',  'TCPIP',   'mes_protocol_type', '0', 'system', NOW());

-- ============================================================
-- 示例查询
-- ============================================================

-- 查询某设备的所有采集点
-- SELECT cp.*
-- FROM mes_collection_point cp
-- INNER JOIN mes_equipment_point ep ON cp.id = ep.point_id
-- WHERE ep.equipment_id = ? AND cp.del_flag = 0 AND ep.del_flag = 0;

-- 查询启用报警的采集点
-- SELECT * FROM mes_collection_point
-- WHERE alarm_enable = 1 AND status = 1 AND del_flag = 0;

-- 查询某类型的采集点
-- SELECT * FROM mes_collection_point
-- WHERE data_type = 'TEMPERATURE' AND status = 1 AND del_flag = 0;

-- 根据模板创建设备采集点关联
-- INSERT INTO mes_equipment_point (equipment_id, point_id, create_by, create_time)
-- SELECT ?, ptd.point_id, 'system', NOW()
-- FROM mes_collection_point_template_detail ptd
-- WHERE ptd.template_id = ?;
