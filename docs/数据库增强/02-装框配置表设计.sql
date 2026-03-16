-- ============================================================
-- 装框配置表 (mes_frame_config)
-- 用途: 管理装框信息,支持按规格配置每框可装数量和框重
-- 基于参考系统: base_frame
-- ============================================================

CREATE TABLE mes_frame_config (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Frame Config ID / 装框配置ID',
    
    -- 🔸框号(唯一标识)
    frame_number            VARCHAR(64)     NOT NULL COMMENT 'Frame Number / 框号',
    
    -- 框重
    frame_weight            DECIMAL(10,2)   NOT NULL COMMENT 'Frame Weight (kg) / 框重(千克)',
    
    -- 框类型
    frame_type              VARCHAR(32)     DEFAULT 'STANDARD' COMMENT 'Frame Type / 框类型(STANDARD标准框/SPECIAL特殊框)',
    
    -- 适用车间/产线
    workshop_id             BIGINT          COMMENT 'Workshop ID / 所属车间ID',
    workshop_name           VARCHAR(128)    COMMENT 'Workshop Name / 车间名称',
    
    -- 🔸规格装框数量配置(JSON格式,灵活配置)
    spec_config             JSON            COMMENT 'Specification Config (JSON) / 规格装框配置(JSON)',
    
    /*
    spec_config JSON结构示例:
    {
        "DN16": 500,
        "DN20": 400,
        "DN25": 300,
        "DN32": 200,
        "DN40": 150,
        "DN50": 100,
        "DN63": 80,
        "DN75": 60,
        "DN90": 50,
        "DN110": 40,
        "DN160": 30,
        "DN200": 20,
        "DN250": 15,
        "DN315": 10,
        "线槽24x14": 200,
        "线槽39x19": 150,
        "蜂窝管33x7": 100
    }
    */
    
    -- 框尺寸(可选)
    frame_length            DECIMAL(10,2)   COMMENT 'Frame Length (cm) / 框长(厘米)',
    frame_width             DECIMAL(10,2)   COMMENT 'Frame Width (cm) / 框宽(厘米)',
    frame_height            DECIMAL(10,2)   COMMENT 'Frame Height (cm) / 框高(厘米)',
    
    -- 框状态
    frame_status            VARCHAR(32)     DEFAULT 'AVAILABLE' COMMENT 'Frame Status / 框状态(AVAILABLE可用/IN_USE使用中/REPAIR维修/SCRAP报废)',
    
    -- 当前位置
    current_location        VARCHAR(128)    COMMENT 'Current Location / 当前位置',
    
    -- 使用统计
    use_count               INT             DEFAULT 0 COMMENT 'Use Count / 使用次数',
    last_use_time           DATETIME        COMMENT 'Last Use Time / 最后使用时间',
    
    -- 采购信息
    purchase_date           DATE            COMMENT 'Purchase Date / 采购日期',
    supplier                VARCHAR(128)    COMMENT 'Supplier / 供应商',
    purchase_price          DECIMAL(10,2)   COMMENT 'Purchase Price / 采购价格',
    
    -- 维护信息
    last_maintenance_time   DATETIME        COMMENT 'Last Maintenance Time / 最后维护时间',
    next_maintenance_time   DATETIME        COMMENT 'Next Maintenance Time / 下次维护时间',
    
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
    UNIQUE KEY uk_frame_number (frame_number),
    KEY idx_workshop (workshop_id),
    KEY idx_frame_status (frame_status),
    KEY idx_status (status)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Frame Configuration / 装框配置表';

-- ============================================================
-- 规格装框映射表 (可选,如不使用JSON)
-- ============================================================

CREATE TABLE mes_frame_spec_mapping (
    -- 主键
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Mapping ID / 映射ID',
    
    -- 关联装框配置
    frame_config_id         BIGINT          NOT NULL COMMENT 'Frame Config ID / 装框配置ID',
    frame_number            VARCHAR(64)     COMMENT 'Frame Number / 框号',
    
    -- 规格信息
    specification           VARCHAR(128)    NOT NULL COMMENT 'Specification / 规格型号',
    spec_code               VARCHAR(64)     COMMENT 'Specification Code / 规格编码',
    
    -- 装框数量
    quantity_per_frame      INT             NOT NULL COMMENT 'Quantity Per Frame / 每框数量',
    
    -- 物料信息(可选)
    material_id             BIGINT          COMMENT 'Material ID / 物料ID',
    material_code           VARCHAR(64)     COMMENT 'Material Code / 物料编码',
    
    -- 公共字段
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag (0=No,1=Yes) / 删除标记',
    
    -- 索引
    KEY idx_frame_config (frame_config_id),
    KEY idx_frame_number (frame_number),
    KEY idx_specification (specification),
    UNIQUE KEY uk_frame_spec (frame_config_id, specification)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Frame Specification Mapping / 框规格映射表';

-- ============================================================
-- 字段说明
-- ============================================================

/*
核心业务逻辑:

1. 装框配置表主要用途:
   - 称重时根据框号自动获取框重
   - 查询某规格产品应装框数量
   - 框资产管理(状态、位置、维护)

2. spec_config JSON字段设计:
   - 优点: 灵活配置,支持任意规格
   - 缺点: 不易查询统计
   - 适用场景: 规格种类较多,配置灵活性要求高

3. mes_frame_spec_mapping 关系表设计:
   - 优点: 易于查询和统计
   - 缺点: 需要维护多条记录
   - 适用场景: 规格种类固定,需要频繁查询

建议: 
- 简单场景用JSON字段
- 复杂场景用关系表
- 也可以两者结合使用

4. 与参考系统的映射:
   本表 -> 参考系统 base_frame
   frame_number -> frame_number
   frame_weight -> frame_weight
   spec_config -> spec16~spec315 等多个字段
*/

-- ============================================================
-- 初始化示例数据
-- ============================================================

-- 示例1: 使用JSON配置
INSERT INTO mes_frame_config (
    frame_number, 
    frame_weight, 
    frame_type,
    spec_config,
    status,
    create_by,
    create_time
) VALUES (
    'FRAME-001',
    15.50,
    'STANDARD',
    '{"DN16": 500, "DN20": 400, "DN25": 300, "DN32": 200, "DN40": 150, "DN50": 100, "DN63": 80, "DN75": 60, "DN90": 50, "DN110": 40}',
    1,
    'system',
    NOW()
);

-- 示例2: 使用关系表配置
INSERT INTO mes_frame_config (
    frame_number, 
    frame_weight, 
    frame_type,
    status,
    create_by,
    create_time
) VALUES (
    'FRAME-002',
    18.00,
    'STANDARD',
    1,
    'system',
    NOW()
);

-- 关联规格映射
INSERT INTO mes_frame_spec_mapping (frame_config_id, frame_number, specification, quantity_per_frame, create_by, create_time) VALUES
(LAST_INSERT_ID(), 'FRAME-002', 'DN16', 500, 'system', NOW()),
(LAST_INSERT_ID(), 'FRAME-002', 'DN20', 400, 'system', NOW()),
(LAST_INSERT_ID(), 'FRAME-002', 'DN25', 300, 'system', NOW()),
(LAST_INSERT_ID(), 'FRAME-002', 'DN32', 200, 'system', NOW());

-- ============================================================
-- 数据字典
-- ============================================================

-- 框类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Frame Type / 框类型', 'mes_frame_type', '0', 'system', NOW(), 'Frame Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Standard / 标准框',    'STANDARD', 'mes_frame_type', '0', 'system', NOW()),
(2, 'Special / 特殊框',     'SPECIAL',  'mes_frame_type', '0', 'system', NOW());

-- 框状态字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Frame Status / 框状态', 'mes_frame_status', '0', 'system', NOW(), 'Frame Status Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Available / 可用',        'AVAILABLE', 'mes_frame_status', '0', 'system', NOW()),
(2, 'In Use / 使用中',         'IN_USE',    'mes_frame_status', '0', 'system', NOW()),
(3, 'Repair / 维修',          'REPAIR',    'mes_frame_status', '0', 'system', NOW()),
(4, 'Scrap / 报废',           'SCRAP',     'mes_frame_status', '0', 'system', NOW());

-- ============================================================
-- 示例查询
-- ============================================================

-- 查询某框号的配置信息
-- SELECT * FROM mes_frame_config WHERE frame_number = 'FRAME-001' AND del_flag = 0;

-- 查询某规格的装框数量(JSON方式)
-- SELECT 
--     frame_number,
--     frame_weight,
--     JSON_EXTRACT(spec_config, '$.DN110') AS dn110_quantity
-- FROM mes_frame_config
-- WHERE JSON_EXTRACT(spec_config, '$.DN110') IS NOT NULL AND del_flag = 0;

-- 查询某规格的装框数量(关系表方式)
-- SELECT 
--     fc.frame_number,
--     fc.frame_weight,
--     fsm.specification,
--     fsm.quantity_per_frame
-- FROM mes_frame_config fc
-- INNER JOIN mes_frame_spec_mapping fsm ON fc.id = fsm.frame_config_id
-- WHERE fsm.specification = 'DN110' AND fc.del_flag = 0 AND fsm.del_flag = 0;

-- 查询可用框列表
-- SELECT * FROM mes_frame_config 
-- WHERE frame_status = 'AVAILABLE' AND status = 1 AND del_flag = 0
-- ORDER BY frame_number;

-- 框使用统计
-- SELECT 
--     frame_number,
--     use_count,
--     last_use_time,
--     DATEDIFF(NOW(), last_use_time) AS days_since_last_use
-- FROM mes_frame_config
-- WHERE del_flag = 0
-- ORDER BY use_count DESC;
