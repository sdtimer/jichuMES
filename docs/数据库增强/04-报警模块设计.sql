-- ============================================================
-- 报警模块设计
-- 包含: mes_alarm_rule(报警规则表) + mes_alarm_record(报警记录表)
-- 用途: 基于采集点的自动报警,支持电流、温度、压力等参数监控
-- 基于参考系统: alarm_rule + alarm_record
-- ============================================================

-- ============================================================
-- 1. 报警规则表 (mes_alarm_rule)
-- ============================================================

CREATE TABLE mes_alarm_rule (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Alarm Rule ID / 报警规则ID',
    
    -- 规则信息
    rule_code               VARCHAR(64)     NOT NULL COMMENT 'Rule Code / 规则编码',
    rule_name               VARCHAR(128)    NOT NULL COMMENT 'Rule Name / 规则名称',
    rule_desc               VARCHAR(500)    COMMENT 'Rule Description / 规则描述',
    
    -- 🔸报警类型和级别
    alarm_type              VARCHAR(32)     NOT NULL COMMENT 'Alarm Type / 报警类型(THRESHOLD阈值/RANGE范围/DEVIATION偏差/TREND趋势)',
    alarm_level             VARCHAR(32)     DEFAULT 'MEDIUM' COMMENT 'Alarm Level / 报警级别(INFO/LOW/MEDIUM/HIGH/CRITICAL)',
    
    -- 🔸关联采集点
    point_id                BIGINT          NOT NULL COMMENT 'Collection Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    COMMENT 'Point Name / 采集点名称',
    
    -- 关联设备
    equipment_id            BIGINT          COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    equipment_name          VARCHAR(128)    COMMENT 'Equipment Name / 设备名称',
    
    -- 关联产线
    line_id                 BIGINT          COMMENT 'Production Line ID / 生产线ID',
    
    -- 🔸阈值配置(THRESHOLD类型)
    threshold_value         DECIMAL(12,3)   COMMENT 'Threshold Value / 阈值',
    comparison_operator     VARCHAR(16)     COMMENT 'Comparison Operator / 比较运算符(>/</>=/<=/=/!=)',
    
    -- 🔸范围配置(RANGE类型)
    range_min               DECIMAL(12,3)   COMMENT 'Range Min Value / 范围最小值',
    range_max               DECIMAL(12,3)   COMMENT 'Range Max Value / 范围最大值',
    
    -- 🔸偏差配置(DEVIATION类型)
    reference_value         DECIMAL(12,3)   COMMENT 'Reference Value / 参考值(标准值)',
    deviation_value         DECIMAL(12,3)   COMMENT 'Allowed Deviation / 允许偏差值',
    deviation_percent       DECIMAL(5,2)    COMMENT 'Allowed Deviation (%) / 允许偏差百分比',
    
    -- 🔸特殊配置(参考系统)
    current_range_limit     DECIMAL(12,3)   COMMENT 'Current Range Limit / 电流极差限值',
    current_sample_time     INT             COMMENT 'Current Sample Time (seconds) / 电流样本时间(秒)',
    torque_upper_limit      DECIMAL(12,3)   COMMENT 'Torque Upper Limit / 扭矩上限',
    torque_lower_limit      DECIMAL(12,3)   COMMENT 'Torque Lower Limit / 扭矩下限',
    
    -- 🔸报警触发条件
    alarm_duration          INT             DEFAULT 0 COMMENT 'Alarm Duration (seconds) / 报警持续时长(秒,0表示立即触发)',
    alarm_interval          INT             DEFAULT 300 COMMENT 'Alarm Interval (seconds) / 报警间隔时长(秒,避免重复报警)',
    
    -- 报警处理
    auto_handle             TINYINT         DEFAULT 0 COMMENT 'Auto Handle (0=No,1=Yes) / 是否自动处理',
    handle_script           TEXT            COMMENT 'Handle Script / 自动处理脚本',
    
    -- 通知配置
    notify_enable           TINYINT         DEFAULT 1 COMMENT 'Notify Enable (0=No,1=Yes) / 是否启用通知',
    notify_type             VARCHAR(64)     DEFAULT 'EMAIL,SMS' COMMENT 'Notify Type / 通知方式(EMAIL/SMS/WECHAT/APP,逗号分隔)',
    notify_users            VARCHAR(500)    COMMENT 'Notify Users / 通知人员(用户ID列表,逗号分隔)',
    
    -- 生效时间段(可选)
    effective_start_time    TIME            COMMENT 'Effective Start Time / 生效开始时间',
    effective_end_time      TIME            COMMENT 'Effective End Time / 生效结束时间',
    
    -- 是否仅工作日生效
    workday_only            TINYINT         DEFAULT 0 COMMENT 'Workday Only (0=No,1=Yes) / 是否仅工作日生效',
    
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
    UNIQUE KEY uk_rule_code (rule_code),
    KEY idx_point (point_id),
    KEY idx_equipment (equipment_id),
    KEY idx_line (line_id),
    KEY idx_alarm_type (alarm_type),
    KEY idx_alarm_level (alarm_level),
    KEY idx_status (status)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Alarm Rule / 报警规则表';

-- ============================================================
-- 2. 报警记录表 (mes_alarm_record)
-- ============================================================

CREATE TABLE mes_alarm_record (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Alarm Record ID / 报警记录ID',
    
    -- 报警编码
    alarm_code              VARCHAR(64)     NOT NULL COMMENT 'Alarm Code / 报警编码',
    
    -- 🔸关联报警规则
    alarm_rule_id           BIGINT          NOT NULL COMMENT 'Alarm Rule ID / 报警规则ID',
    rule_code               VARCHAR(64)     COMMENT 'Rule Code / 规则编码',
    rule_name               VARCHAR(128)    COMMENT 'Rule Name / 规则名称',
    
    -- 报警信息
    alarm_type              VARCHAR(32)     COMMENT 'Alarm Type / 报警类型',
    alarm_level             VARCHAR(32)     COMMENT 'Alarm Level / 报警级别',
    alarm_title             VARCHAR(256)    NOT NULL COMMENT 'Alarm Title / 报警标题',
    alarm_message           TEXT            COMMENT 'Alarm Message / 报警消息',
    
    -- 关联采集点
    point_id                BIGINT          COMMENT 'Collection Point ID / 采集点ID',
    point_code              VARCHAR(64)     COMMENT 'Point Code / 采集点编码',
    point_name              VARCHAR(128)    COMMENT 'Point Name / 采集点名称',
    
    -- 关联设备
    equipment_id            BIGINT          COMMENT 'Equipment ID / 设备ID',
    equipment_code          VARCHAR(64)     COMMENT 'Equipment Code / 设备编码',
    equipment_name          VARCHAR(128)    COMMENT 'Equipment Name / 设备名称',
    
    -- 关联产线
    line_id                 BIGINT          COMMENT 'Production Line ID / 生产线ID',
    
    -- 关联工单
    work_order_id           BIGINT          COMMENT 'Work Order ID / 工单ID',
    work_order_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    
    -- 🔸关联IOT数据
    iot_data_id             BIGINT          COMMENT 'IOT Data ID / 触发报警的IOT数据ID',
    
    -- 🔸报警数据值
    alarm_value             DECIMAL(12,3)   COMMENT 'Alarm Value / 报警时的数据值',
    threshold_value         DECIMAL(12,3)   COMMENT 'Threshold Value / 阈值',
    deviation_value         DECIMAL(12,3)   COMMENT 'Deviation Value / 偏差值',
    
    -- 🔸报警时间
    happen_time             DATETIME        NOT NULL COMMENT 'Alarm Happen Time / 报警发生时间',
    alarm_start_time        DATETIME        COMMENT 'Alarm Start Time / 报警开始时间(持续报警场景)',
    alarm_end_time          DATETIME        COMMENT 'Alarm End Time / 报警结束时间(恢复正常)',
    alarm_duration          INT             COMMENT 'Alarm Duration (seconds) / 报警持续时长(秒)',
    
    -- 🔸报警状态
    alarm_status            VARCHAR(32)     DEFAULT 'ACTIVE' COMMENT 'Alarm Status / 报警状态(ACTIVE活动/ACKNOWLEDGED已确认/HANDLED已处理/RESOLVED已恢复/CLOSED已关闭)',
    
    -- 🔸处理信息
    is_handled              TINYINT         DEFAULT 0 COMMENT 'Is Handled (0=No,1=Yes) / 是否已处理',
    handler_id              BIGINT          COMMENT 'Handler ID / 处理人ID',
    handler_name            VARCHAR(64)     COMMENT 'Handler Name / 处理人姓名',
    handle_time             DATETIME        COMMENT 'Handle Time / 处理时间',
    handle_result           TEXT            COMMENT 'Handle Result / 处理结果',
    handle_method           VARCHAR(128)    COMMENT 'Handle Method / 处理方法',
    
    -- 确认信息
    is_acknowledged         TINYINT         DEFAULT 0 COMMENT 'Is Acknowledged (0=No,1=Yes) / 是否已确认',
    acknowledged_by         BIGINT          COMMENT 'Acknowledged By ID / 确认人ID',
    acknowledged_name       VARCHAR(64)     COMMENT 'Acknowledged Name / 确认人姓名',
    acknowledged_time       DATETIME        COMMENT 'Acknowledged Time / 确认时间',
    
    -- 通知信息
    is_notified             TINYINT         DEFAULT 0 COMMENT 'Is Notified (0=No,1=Yes) / 是否已通知',
    notified_users          VARCHAR(500)    COMMENT 'Notified Users / 已通知人员',
    notify_time             DATETIME        COMMENT 'Notify Time / 通知时间',
    
    -- 🔸关联异常(自动创建异常记录)
    exception_id            BIGINT          COMMENT 'Exception ID / 关联异常ID',
    exception_code          VARCHAR(64)     COMMENT 'Exception Code / 异常编码',
    
    -- 严重程度评估(可由AI或规则自动评估)
    severity_score          INT             COMMENT 'Severity Score (0-100) / 严重程度评分',
    
    -- 附件
    attachment              VARCHAR(500)    COMMENT 'Attachment Path / 附件路径',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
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
-- 字段说明
-- ============================================================

/*
核心业务逻辑:

1. 报警规则类型:
   a) THRESHOLD(阈值): 单一值比较,如温度>200℃
   b) RANGE(范围): 值不在允许范围内,如压力不在10-30MPa之间
   c) DEVIATION(偏差): 偏离标准值,如电流偏差>10%
   d) TREND(趋势): 数据趋势异常(需结合历史数据分析)

2. 报警触发流程:
   a) IOT数据写入mes_iot_data表
   b) 报警引擎读取启用的报警规则
   c) 匹配采集点,进行规则判断
   d) 满足条件创建报警记录
   e) 发送通知(邮件/短信/微信/APP推送)
   f) 可选: 自动创建异常记录

3. 报警持续时长(alarm_duration):
   - 0: 立即触发(数据超限立即报警)
   - >0: 持续超限N秒后才触发(避免瞬时波动)

4. 报警间隔(alarm_interval):
   - 避免同一规则短时间内重复报警
   - 例如设置300秒,则同一规则5分钟内只报警一次

5. 报警状态流转:
   ACTIVE(活动) -> ACKNOWLEDGED(已确认) -> HANDLED(已处理) -> RESOLVED(已恢复) -> CLOSED(已关闭)

6. 与参考系统的映射:
   mes_alarm_rule -> alarm_rule
   mes_alarm_record -> alarm_record
   alarm_duration -> alarm_duration
   alarm_interval -> alarm_interval
   current_range_limit_value -> current_range_limit_value
*/

-- ============================================================
-- 初始化数据字典
-- ============================================================

-- 报警类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Alarm Type / 报警类型', 'mes_alarm_type', '0', 'system', NOW(), 'Alarm Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Threshold / 阈值报警',    'THRESHOLD',  'mes_alarm_type', '0', 'system', NOW()),
(2, 'Range / 范围报警',        'RANGE',      'mes_alarm_type', '0', 'system', NOW()),
(3, 'Deviation / 偏差报警',    'DEVIATION',  'mes_alarm_type', '0', 'system', NOW()),
(4, 'Trend / 趋势报警',        'TREND',      'mes_alarm_type', '0', 'system', NOW());

-- 报警级别字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Alarm Level / 报警级别', 'mes_alarm_level', '0', 'system', NOW(), 'Alarm Level Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Info / 信息',         'INFO',     'mes_alarm_level', '0', 'system', NOW()),
(2, 'Low / 低',            'LOW',      'mes_alarm_level', '0', 'system', NOW()),
(3, 'Medium / 中',         'MEDIUM',   'mes_alarm_level', '0', 'system', NOW()),
(4, 'High / 高',           'HIGH',     'mes_alarm_level', '0', 'system', NOW()),
(5, 'Critical / 严重',     'CRITICAL', 'mes_alarm_level', '0', 'system', NOW());

-- 报警状态字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Alarm Status / 报警状态', 'mes_alarm_status', '0', 'system', NOW(), 'Alarm Status Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Active / 活动',           'ACTIVE',        'mes_alarm_status', '0', 'system', NOW()),
(2, 'Acknowledged / 已确认',   'ACKNOWLEDGED',  'mes_alarm_status', '0', 'system', NOW()),
(3, 'Handled / 已处理',        'HANDLED',       'mes_alarm_status', '0', 'system', NOW()),
(4, 'Resolved / 已恢复',       'RESOLVED',      'mes_alarm_status', '0', 'system', NOW()),
(5, 'Closed / 已关闭',         'CLOSED',        'mes_alarm_status', '0', 'system', NOW());

-- 比较运算符字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Comparison Operator / 比较运算符', 'mes_comparison_operator', '0', 'system', NOW(), 'Comparison Operators');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, '大于 (>)',              '>',   'mes_comparison_operator', '0', 'system', NOW()),
(2, '小于 (<)',              '<',   'mes_comparison_operator', '0', 'system', NOW()),
(3, '大于等于 (>=)',         '>=',  'mes_comparison_operator', '0', 'system', NOW()),
(4, '小于等于 (<=)',         '<=',  'mes_comparison_operator', '0', 'system', NOW()),
(5, '等于 (=)',              '=',   'mes_comparison_operator', '0', 'system', NOW()),
(6, '不等于 (!=)',           '!=',  'mes_comparison_operator', '0', 'system', NOW());

-- ============================================================
-- 初始化示例数据
-- ============================================================

-- 示例1: 温度阈值报警(高温报警)
INSERT INTO mes_alarm_rule (
    rule_code, rule_name, rule_desc, alarm_type, alarm_level,
    point_id, comparison_operator, threshold_value,
    alarm_duration, alarm_interval, notify_enable, status,
    create_by, create_time
) VALUES (
    'ALARM_RULE_001',
    '挤出机温度高温报警',
    '挤出机1区温度超过220℃持续10秒触发报警',
    'THRESHOLD',
    'HIGH',
    (SELECT id FROM mes_collection_point WHERE point_code = 'POINT_TEMP_001'),
    '>',
    220,
    10,
    300,
    1,
    1,
    'system',
    NOW()
);

-- 示例2: 电流范围报警
INSERT INTO mes_alarm_rule (
    rule_code, rule_name, rule_desc, alarm_type, alarm_level,
    point_id, range_min, range_max,
    alarm_duration, alarm_interval, notify_enable, status,
    create_by, create_time
) VALUES (
    'ALARM_RULE_002',
    '主电机电流异常报警',
    '主电机电流不在30-80A范围内',
    'RANGE',
    'MEDIUM',
    (SELECT id FROM mes_collection_point WHERE point_code = 'POINT_CURRENT_001' LIMIT 1),
    30,
    80,
    5,
    180,
    1,
    1,
    'system',
    NOW()
);

-- 示例3: 螺杆转速偏差报警
INSERT INTO mes_alarm_rule (
    rule_code, rule_name, rule_desc, alarm_type, alarm_level,
    point_id, reference_value, deviation_percent,
    alarm_duration, alarm_interval, notify_enable, status,
    create_by, create_time
) VALUES (
    'ALARM_RULE_003',
    '螺杆转速偏差报警',
    '螺杆转速偏离标准值100rpm超过20%',
    'DEVIATION',
    'MEDIUM',
    (SELECT id FROM mes_collection_point WHERE point_code = 'POINT_SPEED_001' LIMIT 1),
    100,
    20,
    0,
    300,
    1,
    1,
    'system',
    NOW()
);

-- ============================================================
-- 示例查询
-- ============================================================

-- 查询活动报警列表
-- SELECT * FROM mes_alarm_record
-- WHERE alarm_status = 'ACTIVE' AND del_flag = 0
-- ORDER BY alarm_level DESC, happen_time DESC;

-- 查询某设备的报警统计
-- SELECT 
--     alarm_level,
--     COUNT(*) AS alarm_count
-- FROM mes_alarm_record
-- WHERE equipment_id = ? AND happen_time >= DATE_SUB(NOW(), INTERVAL 7 DAY)
-- GROUP BY alarm_level;

-- 查询未处理报警
-- SELECT * FROM mes_alarm_record
-- WHERE is_handled = 0 AND del_flag = 0
-- ORDER BY alarm_level DESC, happen_time ASC;

-- 报警规则执行统计
-- SELECT 
--     ar.rule_code,
--     ar.rule_name,
--     COUNT(arc.id) AS triggered_count,
--     MAX(arc.happen_time) AS last_triggered_time
-- FROM mes_alarm_rule ar
-- LEFT JOIN mes_alarm_record arc ON ar.id = arc.alarm_rule_id
-- WHERE ar.status = 1 AND ar.del_flag = 0
-- GROUP BY ar.id, ar.rule_code, ar.rule_name;
