-- ============================================================
-- 联塑机器MES系统 - 基础版业务表初始化脚本
-- Version: V1.0 Standard Edition
-- Date: 2026-02-10
-- Database: mes_liansu
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- 1. 基础数据模块
-- ============================================================

-- 1.1 车间表
CREATE TABLE IF NOT EXISTS mes_workshop (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Workshop ID / 车间ID',
    workshop_code   VARCHAR(64)     NOT NULL COMMENT 'Workshop Code / 车间编码',
    workshop_name   VARCHAR(128)    NOT NULL COMMENT 'Workshop Name / 车间名称',
    workshop_type   VARCHAR(32)     COMMENT 'Workshop Type / 车间类型',
    area            DECIMAL(10,2)   COMMENT 'Area (sqm) / 车间面积(平方米)',
    manager         VARCHAR(64)     COMMENT 'Manager / 车间负责人',
    phone           VARCHAR(32)     COMMENT 'Contact Phone / 联系电话',
    address         VARCHAR(256)    COMMENT 'Address / 车间地址',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_ws_code (workshop_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Workshop / 车间信息表';

-- 1.2 产线表（基础版）
CREATE TABLE IF NOT EXISTS mes_production_line (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Line ID / 生产线ID',
    line_code       VARCHAR(64)     NOT NULL COMMENT 'Line Code / 生产线编码',
    line_name       VARCHAR(128)    NOT NULL COMMENT 'Line Name / 生产线名称',
    workshop_id     BIGINT          NOT NULL COMMENT 'Workshop ID / 所属车间ID',
    line_type       VARCHAR(32)     COMMENT 'Line Type (PIPE/PROFILE/SHEET) / 生产线类型',
    capacity        DECIMAL(10,2)   COMMENT 'Rated Capacity (m/h) / 额定产能(米/小时)',
    iot_device_id   VARCHAR(128)    COMMENT 'IOT Device ID / IOT设备标识',
    iot_enable      TINYINT         DEFAULT 0 COMMENT 'IOT Enabled (0=No,1=Yes) / IOT启用',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_line_code (line_code),
    KEY idx_line_workshop (workshop_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Production Line (Standard) / 生产线信息表（基础版）';

-- 1.3 设备表
CREATE TABLE IF NOT EXISTS mes_equipment (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Equipment ID / 设备ID',
    equip_code      VARCHAR(64)     NOT NULL COMMENT 'Equipment Code / 设备编码',
    equip_name      VARCHAR(128)    NOT NULL COMMENT 'Equipment Name / 设备名称',
    equip_type      VARCHAR(32)     COMMENT 'Equipment Type / 设备类型',
    line_id         BIGINT          COMMENT 'Production Line ID / 所属产线ID',
    workshop_id     BIGINT          COMMENT 'Workshop ID / 所属车间ID',
    brand           VARCHAR(64)     COMMENT 'Brand / 品牌',
    model           VARCHAR(64)     COMMENT 'Model / 型号',
    serial_number   VARCHAR(128)    COMMENT 'Serial Number / 出厂编号',
    purchase_date   DATE            COMMENT 'Purchase Date / 购入日期',
    install_date    DATE            COMMENT 'Install Date / 安装日期',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_equip_code (equip_code),
    KEY idx_equip_line (line_id),
    KEY idx_equip_workshop (workshop_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Equipment / 设备信息表';

-- 1.4 班次表
CREATE TABLE IF NOT EXISTS mes_shift (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Shift ID / 班次ID',
    shift_code      VARCHAR(32)     NOT NULL COMMENT 'Shift Code / 班次编码',
    shift_name      VARCHAR(64)     NOT NULL COMMENT 'Shift Name / 班次名称',
    start_time      TIME            NOT NULL COMMENT 'Start Time / 开始时间',
    end_time        TIME            NOT NULL COMMENT 'End Time / 结束时间',
    cross_day       TINYINT         DEFAULT 0 COMMENT 'Cross Day (0=No,1=Yes) / 是否跨天',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_shift_code (shift_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Shift / 班次信息表';

-- 1.5 员工表
CREATE TABLE IF NOT EXISTS mes_employee (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Employee ID / 员工ID',
    emp_code        VARCHAR(32)     NOT NULL COMMENT 'Employee Code / 员工编号',
    emp_name        VARCHAR(64)     NOT NULL COMMENT 'Employee Name / 员工姓名',
    phone           VARCHAR(32)     COMMENT 'Phone / 联系电话',
    email           VARCHAR(128)    COMMENT 'Email / 电子邮箱',
    workshop_id     BIGINT          COMMENT 'Workshop ID / 所属车间ID',
    line_id         BIGINT          COMMENT 'Production Line ID / 默认产线ID',
    shift_id        BIGINT          COMMENT 'Shift ID / 默认班次ID',
    position        VARCHAR(32)     COMMENT 'Position (OPERATOR/INSPECTOR/SUPERVISOR) / 岗位',
    user_id         BIGINT          COMMENT 'System User ID / 关联系统用户ID',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_emp_code (emp_code),
    KEY idx_emp_workshop (workshop_id),
    KEY idx_emp_line (line_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Employee / 员工信息表';

-- 1.6 物料表（基础版 V1.1增强）
CREATE TABLE IF NOT EXISTS mes_material (
    id                      BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Material ID / 物料ID',
    material_code           VARCHAR(64)     NOT NULL COMMENT 'Material Code / 物料编码',
    material_name           VARCHAR(256)    NOT NULL COMMENT 'Material Name / 物料名称',
    material_type           VARCHAR(32)     COMMENT 'Material Type / 物料类型',
    material_broad_code     VARCHAR(64)     COMMENT 'Material Broad Code / 物料大类编码',
    material_broad          VARCHAR(128)    COMMENT 'Material Broad / 物料大类',
    category                VARCHAR(64)     COMMENT 'Category / 物料分类',
    product_series          VARCHAR(64)     COMMENT 'Product Series / 产品系列',
    spec                    VARCHAR(256)    COMMENT 'Specification / 规格型号',
    unit                    VARCHAR(16)     DEFAULT 'm' COMMENT 'Unit (m/kg/pcs) / 计量单位',
    upper_limit             DECIMAL(10,3)   COMMENT 'Upper Limit (kg/m) / 米重上限',
    lower_limit             DECIMAL(10,3)   COMMENT 'Lower Limit (kg/m) / 米重下限',
    standard_meter_weight   DECIMAL(10,3)   COMMENT 'Standard Linear Density (kg/m) / 标准米重',
    packing_weight          DECIMAL(10,3)   COMMENT 'Packing Weight (kg) / 包装重量',
    status                  TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order              INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by               VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time             DATETIME        COMMENT 'Created Time / 创建时间',
    update_by               VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time             DATETIME        COMMENT 'Updated Time / 更新时间',
    remark                  VARCHAR(500)    COMMENT 'Remark / 备注',
    erp_sync_time           DATETIME        COMMENT 'ERP Sync Time / ERP同步时间',
    erp_code                VARCHAR(64)     COMMENT 'ERP Code / ERP物料编码',
    del_flag                TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_material_code (material_code),
    KEY idx_product_series (product_series),
    KEY idx_material_broad (material_broad_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Material (Standard) / 物料信息表（基础版）';

-- ============================================================
-- 2. 生产管理模块
-- ============================================================

-- 2.1 生产订单表
CREATE TABLE IF NOT EXISTS mes_production_order (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Order ID / 订单ID',
    order_code      VARCHAR(64)     NOT NULL COMMENT 'Order Code / 订单编码',
    order_name      VARCHAR(256)    COMMENT 'Order Name / 订单名称',
    customer_name   VARCHAR(256)    COMMENT 'Customer Name / 客户名称',
    customer_code   VARCHAR(64)     COMMENT 'Customer Code / 客户编码',
    material_id     BIGINT          NOT NULL COMMENT 'Material ID / 物料ID',
    material_code   VARCHAR(64)     COMMENT 'Material Code / 物料编码',
    material_name   VARCHAR(256)    COMMENT 'Material Name / 物料名称',
    planned_qty     DECIMAL(15,2)   NOT NULL COMMENT 'Planned Quantity / 计划数量',
    completed_qty   DECIMAL(15,2)   DEFAULT 0 COMMENT 'Completed Quantity / 完成数量',
    unit            VARCHAR(16)     DEFAULT 'm' COMMENT 'Unit / 计量单位',
    planned_start   DATE            COMMENT 'Planned Start Date / 计划开始日期',
    planned_end     DATE            COMMENT 'Planned End Date / 计划结束日期',
    actual_start    DATETIME        COMMENT 'Actual Start Time / 实际开始时间',
    actual_end      DATETIME        COMMENT 'Actual End Time / 实际结束时间',
    priority        INT             DEFAULT 0 COMMENT 'Priority (0=Normal,1=High,2=Urgent) / 优先级',
    status          VARCHAR(16)     DEFAULT 'DRAFT' COMMENT 'Status (DRAFT/RELEASED/IN_PROGRESS/COMPLETED/CLOSED) / 订单状态',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_order_code (order_code),
    KEY idx_po_material (material_id),
    KEY idx_po_status (status),
    KEY idx_po_planned_start (planned_start)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Production Order / 生产订单表';

-- 2.2 工单表（基础版）
CREATE TABLE IF NOT EXISTS mes_work_order (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Work Order ID / 工单ID',
    wo_code         VARCHAR(64)     NOT NULL COMMENT 'Work Order Code / 工单编码',
    order_id        BIGINT          NOT NULL COMMENT 'Production Order ID / 所属订单ID',
    order_code      VARCHAR(64)     COMMENT 'Production Order Code / 所属订单编码',
    material_id     BIGINT          NOT NULL COMMENT 'Material ID / 物料ID',
    material_code   VARCHAR(64)     COMMENT 'Material Code / 物料编码',
    material_name   VARCHAR(256)    COMMENT 'Material Name / 物料名称',
    line_id         BIGINT          COMMENT 'Production Line ID / 生产线ID',
    line_name       VARCHAR(128)    COMMENT 'Line Name / 生产线名称',
    shift_id        BIGINT          COMMENT 'Shift ID / 班次ID',
    operator_id     BIGINT          COMMENT 'Operator ID / 操作员ID',
    operator_name   VARCHAR(64)     COMMENT 'Operator Name / 操作员名称',
    planned_qty     DECIMAL(15,2)   NOT NULL COMMENT 'Planned Quantity / 计划数量',
    completed_qty   DECIMAL(15,2)   DEFAULT 0 COMMENT 'Completed Quantity / 完成数量',
    good_qty        DECIMAL(15,2)   DEFAULT 0 COMMENT 'Good Quantity / 良品数量',
    defect_qty      DECIMAL(15,2)   DEFAULT 0 COMMENT 'Defect Quantity / 不良数量',
    unit            VARCHAR(16)     DEFAULT 'm' COMMENT 'Unit / 计量单位',
    total_weight    DECIMAL(15,3)   DEFAULT 0 COMMENT 'Total Weight (kg) / 总重量(千克)',
    total_length    DECIMAL(15,2)   DEFAULT 0 COMMENT 'Total Length (m) / 总长度(米)',
    planned_start   DATETIME        COMMENT 'Planned Start Time / 计划开始时间',
    planned_end     DATETIME        COMMENT 'Planned End Time / 计划结束时间',
    actual_start    DATETIME        COMMENT 'Actual Start Time / 实际开始时间',
    actual_end      DATETIME        COMMENT 'Actual End Time / 实际结束时间',
    status          VARCHAR(16)     DEFAULT 'CREATED' COMMENT 'Status (CREATED/DISPATCHED/IN_PROGRESS/PAUSED/COMPLETED/CLOSED) / 工单状态',
    dispatch_time   DATETIME        COMMENT 'Dispatch Time / 派工时间',
    dispatch_by     VARCHAR(64)     COMMENT 'Dispatched By / 派工人',
    complete_time   DATETIME        COMMENT 'Complete Time / 完工时间',
    priority        INT             DEFAULT 0 COMMENT 'Priority (0=Normal,1=High,2=Urgent) / 优先级',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_wo_code (wo_code),
    KEY idx_wo_order (order_id),
    KEY idx_wo_line (line_id),
    KEY idx_wo_status (status),
    KEY idx_wo_operator (operator_id),
    KEY idx_wo_actual_start (actual_start),
    KEY idx_wo_planned_start (planned_start)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Work Order (Standard) / 工单表（基础版）';

-- 2.3 报工记录表
CREATE TABLE IF NOT EXISTS mes_work_report (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Report ID / 报工ID',
    report_code     VARCHAR(64)     NOT NULL COMMENT 'Report Code / 报工编码',
    wo_id           BIGINT          NOT NULL COMMENT 'Work Order ID / 工单ID',
    wo_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    line_id         BIGINT          COMMENT 'Production Line ID / 生产线ID',
    shift_id        BIGINT          COMMENT 'Shift ID / 班次ID',
    operator_id     BIGINT          COMMENT 'Operator ID / 操作员ID',
    operator_name   VARCHAR(64)     COMMENT 'Operator Name / 操作员名称',
    report_type     VARCHAR(16)     DEFAULT 'NORMAL' COMMENT 'Report Type (NORMAL/COMPLETE) / 报工类型',
    output_qty      DECIMAL(15,2)   DEFAULT 0 COMMENT 'Output Quantity / 产出数量',
    good_qty        DECIMAL(15,2)   DEFAULT 0 COMMENT 'Good Quantity / 良品数量',
    defect_qty      DECIMAL(15,2)   DEFAULT 0 COMMENT 'Defect Quantity / 不良数量',
    unit            VARCHAR(16)     DEFAULT 'm' COMMENT 'Unit / 计量单位',
    weight          DECIMAL(15,3)   DEFAULT 0 COMMENT 'Weight (kg) / 重量(千克)',
    length          DECIMAL(15,2)   DEFAULT 0 COMMENT 'Length (m) / 长度(米)',
    data_source     VARCHAR(16)     DEFAULT 'MANUAL' COMMENT 'Data Source (MANUAL/IOT/MIXED) / 数据来源',
    report_time     DATETIME        COMMENT 'Report Time / 报工时间',
    start_time      DATETIME        COMMENT 'Period Start Time / 本次开始时间',
    end_time        DATETIME        COMMENT 'Period End Time / 本次结束时间',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_report_code (report_code),
    KEY idx_wr_wo (wo_id),
    KEY idx_wr_line (line_id),
    KEY idx_wr_operator (operator_id),
    KEY idx_wr_report_time (report_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Work Report / 报工记录表';

-- ============================================================
-- 3. IOT数据模块
-- ============================================================

-- 3.1 IOT数据总表（基础版）
CREATE TABLE IF NOT EXISTS mes_iot_data (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'IOT Data ID / IOT数据ID',
    device_id       VARCHAR(128)    NOT NULL COMMENT 'Device ID / IOT设备标识',
    line_id         BIGINT          COMMENT 'Production Line ID / 生产线ID',
    wo_id           BIGINT          COMMENT 'Work Order ID / 关联工单ID',
    data_type       VARCHAR(16)     NOT NULL COMMENT 'Data Type (LENGTH/WEIGHT/STATUS) / 数据类型',
    data_value      DECIMAL(15,4)   COMMENT 'Data Value / 数据值',
    data_unit       VARCHAR(16)     COMMENT 'Data Unit / 数据单位',
    status_value    VARCHAR(32)     COMMENT 'Status Value (for STATUS type) / 状态值',
    collect_time    DATETIME        NOT NULL COMMENT 'Collect Time / 采集时间',
    receive_time    DATETIME        COMMENT 'Receive Time / 接收时间',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    KEY idx_iot_device (device_id),
    KEY idx_iot_line (line_id),
    KEY idx_iot_wo (wo_id),
    KEY idx_iot_type (data_type),
    KEY idx_iot_collect_time (collect_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='IOT Data (Standard) / IOT数据表（基础版）';

-- 3.2 计米数据表
CREATE TABLE IF NOT EXISTS mes_length_data (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'ID / 主键ID',
    device_id       VARCHAR(128)    NOT NULL COMMENT 'Device ID / IOT设备标识',
    line_id         BIGINT          NOT NULL COMMENT 'Production Line ID / 生产线ID',
    wo_id           BIGINT          COMMENT 'Work Order ID / 关联工单ID',
    current_length  DECIMAL(15,2)   COMMENT 'Current Accumulated Length (m) / 当前累计长度(米)',
    increment       DECIMAL(15,2)   COMMENT 'Incremental Length (m) / 增量长度(米)',
    speed           DECIMAL(10,2)   COMMENT 'Line Speed (m/min) / 线速度(米/分钟)',
    collect_time    DATETIME        NOT NULL COMMENT 'Collect Time / 采集时间',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    KEY idx_ld_line (line_id),
    KEY idx_ld_wo (wo_id),
    KEY idx_ld_collect_time (collect_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Length Measurement Data / 计米数据表';

-- 3.3 称重数据表
CREATE TABLE IF NOT EXISTS mes_weight_data (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'ID / 主键ID',
    device_id       VARCHAR(128)    NOT NULL COMMENT 'Device ID / IOT设备标识',
    line_id         BIGINT          NOT NULL COMMENT 'Production Line ID / 生产线ID',
    wo_id           BIGINT          COMMENT 'Work Order ID / 关联工单ID',
    weight          DECIMAL(15,3)   COMMENT 'Weight (kg) / 重量(千克)',
    piece_count     INT             COMMENT 'Piece Count / 件数',
    collect_time    DATETIME        NOT NULL COMMENT 'Collect Time / 采集时间',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    KEY idx_wd_line (line_id),
    KEY idx_wd_wo (wo_id),
    KEY idx_wd_collect_time (collect_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Weight Measurement Data / 称重数据表';

-- ============================================================
-- 4. 质量管理模块
-- ============================================================

-- 4.1 质检记录表
CREATE TABLE IF NOT EXISTS mes_quality_check (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Check ID / 质检ID',
    check_code      VARCHAR(64)     NOT NULL COMMENT 'Check Code / 质检编码',
    wo_id           BIGINT          NOT NULL COMMENT 'Work Order ID / 工单ID',
    wo_code         VARCHAR(64)     COMMENT 'Work Order Code / 工单编码',
    line_id         BIGINT          COMMENT 'Production Line ID / 生产线ID',
    material_id     BIGINT          COMMENT 'Material ID / 物料ID',
    check_type      VARCHAR(16)     NOT NULL COMMENT 'Check Type (FIRST/PATROL/FINAL) / 质检类型',
    result          VARCHAR(8)      COMMENT 'Result (PASS/FAIL) / 检验结果',
    inspector_id    BIGINT          COMMENT 'Inspector ID / 质检员ID',
    inspector_name  VARCHAR(64)     COMMENT 'Inspector Name / 质检员姓名',
    check_time      DATETIME        COMMENT 'Check Time / 检验时间',
    sample_qty      INT             DEFAULT 1 COMMENT 'Sample Quantity / 抽样数量',
    pass_qty        INT             DEFAULT 0 COMMENT 'Pass Quantity / 合格数量',
    fail_qty        INT             DEFAULT 0 COMMENT 'Fail Quantity / 不合格数量',
    description     VARCHAR(1000)   COMMENT 'Description / 检验描述',
    attachment      VARCHAR(500)    COMMENT 'Attachment Path / 附件路径',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Draft,1=Confirmed) / 状态',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_check_code (check_code),
    KEY idx_qc_wo (wo_id),
    KEY idx_qc_line (line_id),
    KEY idx_qc_type (check_type),
    KEY idx_qc_result (result),
    KEY idx_qc_check_time (check_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Quality Check Record / 质检记录表';

-- 4.2 质检明细表
CREATE TABLE IF NOT EXISTS mes_quality_check_detail (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Detail ID / 明细ID',
    check_id        BIGINT          NOT NULL COMMENT 'Check Record ID / 质检记录ID',
    item_name       VARCHAR(128)    NOT NULL COMMENT 'Check Item Name / 检查项名称',
    item_result     VARCHAR(8)      COMMENT 'Item Result (PASS/FAIL) / 检查结果',
    description     VARCHAR(500)    COMMENT 'Description / 描述说明',
    attachment      VARCHAR(500)    COMMENT 'Attachment Path / 附件路径',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    KEY idx_qcd_check (check_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Quality Check Detail / 质检明细表';

-- ============================================================
-- 5. 异常管理模块
-- ============================================================

-- 5.1 异常记录表
CREATE TABLE IF NOT EXISTS mes_exception (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Exception ID / 异常ID',
    exception_code  VARCHAR(64)     NOT NULL COMMENT 'Exception Code / 异常编码',
    wo_id           BIGINT          COMMENT 'Work Order ID / 关联工单ID',
    wo_code         VARCHAR(64)     COMMENT 'Work Order Code / 关联工单编码',
    line_id         BIGINT          COMMENT 'Production Line ID / 生产线ID',
    exception_type  VARCHAR(32)     NOT NULL COMMENT 'Exception Type (QUALITY/EQUIPMENT/MATERIAL/SAFETY/OTHER) / 异常类型',
    severity        VARCHAR(16)     DEFAULT 'MEDIUM' COMMENT 'Severity (LOW/MEDIUM/HIGH/CRITICAL) / 严重程度',
    title           VARCHAR(256)    NOT NULL COMMENT 'Title / 异常标题',
    description     TEXT            COMMENT 'Description / 异常描述',
    attachment      VARCHAR(500)    COMMENT 'Attachment Path / 附件路径',
    reporter_id     BIGINT          COMMENT 'Reporter ID / 上报人ID',
    reporter_name   VARCHAR(64)     COMMENT 'Reporter Name / 上报人姓名',
    report_time     DATETIME        COMMENT 'Report Time / 上报时间',
    assignee_id     BIGINT          COMMENT 'Assignee ID / 处理人ID',
    assignee_name   VARCHAR(64)     COMMENT 'Assignee Name / 处理人姓名',
    assign_time     DATETIME        COMMENT 'Assign Time / 分配时间',
    handle_result   TEXT            COMMENT 'Handle Result / 处理结果',
    handle_time     DATETIME        COMMENT 'Handle Time / 处理时间',
    close_time      DATETIME        COMMENT 'Close Time / 关闭时间',
    close_by        VARCHAR(64)     COMMENT 'Closed By / 关闭人',
    status          VARCHAR(16)     DEFAULT 'REPORTED' COMMENT 'Status (REPORTED/ASSIGNED/HANDLING/CLOSED) / 异常状态',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    UNIQUE KEY uk_exception_code (exception_code),
    KEY idx_exc_wo (wo_id),
    KEY idx_exc_line (line_id),
    KEY idx_exc_type (exception_type),
    KEY idx_exc_status (status),
    KEY idx_exc_report_time (report_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Exception Record / 异常记录表';

-- ============================================================
-- 6. 系统管理模块
-- ============================================================

-- 6.1 系统参数表
CREATE TABLE IF NOT EXISTS mes_system_config (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'Config ID / 配置ID',
    config_key      VARCHAR(128)    NOT NULL COMMENT 'Config Key / 配置键',
    config_value    VARCHAR(1000)   COMMENT 'Config Value / 配置值',
    config_name     VARCHAR(256)    COMMENT 'Config Name / 配置名称',
    config_group    VARCHAR(64)     DEFAULT 'SYSTEM' COMMENT 'Config Group / 配置分组',
    value_type      VARCHAR(16)     DEFAULT 'STRING' COMMENT 'Value Type (STRING/NUMBER/BOOLEAN/JSON) / 值类型',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    sort_order      INT             DEFAULT 0 COMMENT 'Sort Order / 排序',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    UNIQUE KEY uk_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='System Config / 系统参数表';

-- 6.2 IOT配置表
CREATE TABLE IF NOT EXISTS mes_iot_config (
    id              BIGINT          PRIMARY KEY AUTO_INCREMENT COMMENT 'IOT Config ID / IOT配置ID',
    config_name     VARCHAR(128)    NOT NULL COMMENT 'Config Name / 配置名称',
    line_id         BIGINT          NOT NULL COMMENT 'Production Line ID / 生产线ID',
    device_id       VARCHAR(128)    NOT NULL COMMENT 'IOT Device ID / IOT设备标识',
    protocol        VARCHAR(16)     DEFAULT 'REST' COMMENT 'Protocol (REST/MQTT) / 通信协议',
    endpoint_url    VARCHAR(512)    COMMENT 'Endpoint URL / 接口地址',
    mqtt_topic      VARCHAR(256)    COMMENT 'MQTT Topic / MQTT主题',
    data_type       VARCHAR(16)     NOT NULL COMMENT 'Data Type (LENGTH/WEIGHT/STATUS) / 数据类型',
    poll_interval   INT             DEFAULT 5 COMMENT 'Poll Interval (seconds) / 轮询间隔(秒)',
    data_mapping    TEXT            COMMENT 'Data Mapping (JSON) / 数据字段映射(JSON)',
    status          TINYINT         DEFAULT 1 COMMENT 'Status (0=Disabled,1=Enabled) / 状态',
    last_connect    DATETIME        COMMENT 'Last Connect Time / 最后连接时间',
    connect_status  TINYINT         DEFAULT 0 COMMENT 'Connect Status (0=Disconnected,1=Connected) / 连接状态',
    create_by       VARCHAR(64)     COMMENT 'Created By / 创建人',
    create_time     DATETIME        COMMENT 'Created Time / 创建时间',
    update_by       VARCHAR(64)     COMMENT 'Updated By / 更新人',
    update_time     DATETIME        COMMENT 'Updated Time / 更新时间',
    remark          VARCHAR(500)    COMMENT 'Remark / 备注',
    del_flag        TINYINT         DEFAULT 0 COMMENT 'Delete Flag / 删除标记',
    KEY idx_iotc_line (line_id),
    KEY idx_iotc_device (device_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='IOT Config / IOT配置表';

-- ============================================================
-- 7. 视图
-- ============================================================

-- 7.1 工单状态视图
CREATE OR REPLACE VIEW v_work_order_status AS
SELECT 
    wo.id AS wo_id,
    wo.wo_code,
    wo.order_id,
    po.order_code,
    wo.material_code,
    wo.material_name,
    wo.line_id,
    wo.line_name,
    wo.operator_name,
    wo.planned_qty,
    wo.completed_qty,
    wo.good_qty,
    wo.defect_qty,
    wo.unit,
    wo.total_weight,
    wo.total_length,
    wo.status AS wo_status,
    wo.priority,
    wo.planned_start,
    wo.planned_end,
    wo.actual_start,
    wo.actual_end,
    wo.dispatch_time,
    wo.complete_time,
    CASE 
        WHEN wo.planned_qty > 0 
        THEN ROUND(wo.completed_qty / wo.planned_qty * 100, 2)
        ELSE 0 
    END AS completion_rate,
    TIMESTAMPDIFF(MINUTE, wo.actual_start, IFNULL(wo.actual_end, NOW())) AS duration_minutes
FROM mes_work_order wo
LEFT JOIN mes_production_order po ON wo.order_id = po.id
WHERE wo.del_flag = 0;

-- 7.2 日产量统计视图
CREATE OR REPLACE VIEW v_daily_output AS
SELECT 
    DATE(wr.report_time) AS report_date,
    wr.line_id,
    pl.line_name,
    wo.material_code,
    wo.material_name,
    wo.unit,
    COUNT(DISTINCT wr.wo_id) AS work_order_count,
    SUM(wr.output_qty) AS total_output,
    SUM(wr.good_qty) AS total_good,
    SUM(wr.defect_qty) AS total_defect,
    SUM(wr.weight) AS total_weight,
    SUM(wr.length) AS total_length,
    CASE 
        WHEN SUM(wr.output_qty) > 0 
        THEN ROUND(SUM(wr.good_qty) / SUM(wr.output_qty) * 100, 2)
        ELSE 0 
    END AS pass_rate
FROM mes_work_report wr
LEFT JOIN mes_work_order wo ON wr.wo_id = wo.id
LEFT JOIN mes_production_line pl ON wr.line_id = pl.id
WHERE wr.del_flag = 0
GROUP BY DATE(wr.report_time), wr.line_id, pl.line_name, wo.material_code, wo.material_name, wo.unit;

-- 7.3 月产量统计视图
CREATE OR REPLACE VIEW v_monthly_output AS
SELECT 
    DATE_FORMAT(wr.report_time, '%Y-%m') AS report_month,
    wr.line_id,
    pl.line_name,
    COUNT(DISTINCT wr.wo_id) AS work_order_count,
    COUNT(wr.id) AS report_count,
    SUM(wr.output_qty) AS total_output,
    SUM(wr.good_qty) AS total_good,
    SUM(wr.defect_qty) AS total_defect,
    SUM(wr.weight) AS total_weight,
    SUM(wr.length) AS total_length,
    CASE 
        WHEN SUM(wr.output_qty) > 0 
        THEN ROUND(SUM(wr.good_qty) / SUM(wr.output_qty) * 100, 2)
        ELSE 0 
    END AS pass_rate
FROM mes_work_report wr
LEFT JOIN mes_production_line pl ON wr.line_id = pl.id
WHERE wr.del_flag = 0
GROUP BY DATE_FORMAT(wr.report_time, '%Y-%m'), wr.line_id, pl.line_name;

-- ============================================================
-- 8. 初始化数据
-- ============================================================

-- 8.1 默认班次
INSERT INTO mes_shift (shift_code, shift_name, start_time, end_time, cross_day, status, sort_order, create_by, create_time) VALUES
('DAY',   'Day Shift / 白班',   '08:00:00', '20:00:00', 0, 1, 1, 'system', NOW()),
('NIGHT', 'Night Shift / 夜班', '20:00:00', '08:00:00', 1, 1, 2, 'system', NOW());

-- 8.2 系统参数
INSERT INTO mes_system_config (config_key, config_value, config_name, config_group, value_type, sort_order, create_by, create_time) VALUES
('default_language',       'en',         'Default Language / 默认语言',              'I18N',    'STRING',  1, 'system', NOW()),
('supported_languages',    'en,zh_CN',   'Supported Languages / 支持的语言',         'I18N',    'STRING',  2, 'system', NOW()),
('date_format',            'YYYY-MM-DD', 'Date Format / 日期格式',                   'I18N',    'STRING',  3, 'system', NOW()),
('time_format',            'HH:mm:ss',   'Time Format / 时间格式',                   'I18N',    'STRING',  4, 'system', NOW()),
('timezone',               'UTC',        'Timezone / 系统时区',                      'I18N',    'STRING',  5, 'system', NOW()),
('order_code_prefix',      'PO',         'Order Code Prefix / 订单编码前缀',         'CODE',    'STRING',  10, 'system', NOW()),
('wo_code_prefix',          'WO',         'Work Order Code Prefix / 工单编码前缀',    'CODE',    'STRING',  11, 'system', NOW()),
('report_code_prefix',      'WR',         'Work Report Code Prefix / 报工编码前缀',   'CODE',    'STRING',  12, 'system', NOW()),
('qc_code_prefix',          'QC',         'Quality Check Code Prefix / 质检编码前缀',  'CODE',    'STRING',  13, 'system', NOW()),
('exc_code_prefix',         'EXC',        'Exception Code Prefix / 异常编码前缀',     'CODE',    'STRING',  14, 'system', NOW()),
('code_date_format',        'yyyyMMdd',   'Code Date Format / 编码日期格式',           'CODE',    'STRING',  15, 'system', NOW()),
('code_seq_length',         '4',          'Code Sequence Length / 编码序号位数',       'CODE',    'NUMBER',  16, 'system', NOW()),
('iot_poll_interval',       '5',          'IOT Poll Interval (s) / IOT轮询间隔(秒)',  'IOT',     'NUMBER',  20, 'system', NOW()),
('iot_data_retain_days',    '365',        'IOT Data Retain Days / IOT数据保留天数',    'IOT',     'NUMBER',  21, 'system', NOW()),
('auto_close_completed',    'false',      'Auto Close Completed / 完工后自动关闭',     'PRODUCTION', 'BOOLEAN', 30, 'system', NOW()),
('report_allow_exceed',     'true',       'Allow Exceed Planned / 允许超额报工',       'PRODUCTION', 'BOOLEAN', 31, 'system', NOW()),
('system_name',             'Liansu Machine MES', 'System Name / 系统名称',           'SYSTEM',  'STRING',  40, 'system', NOW()),
('system_version',          'Standard V1.0', 'System Version / 系统版本',             'SYSTEM',  'STRING',  41, 'system', NOW());

-- 8.3 若依字典数据 - 工单状态
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Work Order Status / 工单状态', 'mes_wo_status', '0', 'admin', NOW(), 'Work Order Status Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Created / 已创建',      'CREATED',      'mes_wo_status', '0', 'admin', NOW()),
(2, 'Dispatched / 已派工',    'DISPATCHED',   'mes_wo_status', '0', 'admin', NOW()),
(3, 'In Progress / 生产中',   'IN_PROGRESS',  'mes_wo_status', '0', 'admin', NOW()),
(4, 'Paused / 已暂停',        'PAUSED',       'mes_wo_status', '0', 'admin', NOW()),
(5, 'Completed / 已完工',     'COMPLETED',    'mes_wo_status', '0', 'admin', NOW()),
(6, 'Closed / 已关闭',        'CLOSED',       'mes_wo_status', '0', 'admin', NOW());

-- 订单状态字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Production Order Status / 订单状态', 'mes_po_status', '0', 'admin', NOW(), 'Production Order Status Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Draft / 草稿',           'DRAFT',        'mes_po_status', '0', 'admin', NOW()),
(2, 'Released / 已下发',       'RELEASED',     'mes_po_status', '0', 'admin', NOW()),
(3, 'In Progress / 生产中',    'IN_PROGRESS',  'mes_po_status', '0', 'admin', NOW()),
(4, 'Completed / 已完成',      'COMPLETED',    'mes_po_status', '0', 'admin', NOW()),
(5, 'Closed / 已关闭',         'CLOSED',       'mes_po_status', '0', 'admin', NOW());

-- 异常类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Exception Type / 异常类型', 'mes_exc_type', '0', 'admin', NOW(), 'Exception Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Quality / 质量异常',     'QUALITY',    'mes_exc_type', '0', 'admin', NOW()),
(2, 'Equipment / 设备异常',   'EQUIPMENT',  'mes_exc_type', '0', 'admin', NOW()),
(3, 'Material / 物料异常',    'MATERIAL',   'mes_exc_type', '0', 'admin', NOW()),
(4, 'Safety / 安全异常',      'SAFETY',     'mes_exc_type', '0', 'admin', NOW()),
(5, 'Other / 其他异常',       'OTHER',      'mes_exc_type', '0', 'admin', NOW());

-- 质检类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Quality Check Type / 质检类型', 'mes_qc_type', '0', 'admin', NOW(), 'Quality Check Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'First Check / 首检',     'FIRST',   'mes_qc_type', '0', 'admin', NOW()),
(2, 'Patrol Check / 巡检',    'PATROL',  'mes_qc_type', '0', 'admin', NOW()),
(3, 'Final Check / 终检',     'FINAL',   'mes_qc_type', '0', 'admin', NOW());

-- IOT数据类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('IOT Data Type / IOT数据类型', 'mes_iot_type', '0', 'admin', NOW(), 'IOT Data Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Length / 计米',    'LENGTH',  'mes_iot_type', '0', 'admin', NOW()),
(2, 'Weight / 称重',    'WEIGHT',  'mes_iot_type', '0', 'admin', NOW()),
(3, 'Status / 设备状态', 'STATUS',  'mes_iot_type', '0', 'admin', NOW());

-- 异常严重程度字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Exception Severity / 异常严重程度', 'mes_exc_severity', '0', 'admin', NOW(), 'Exception Severity Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Low / 低',         'LOW',      'mes_exc_severity', '0', 'admin', NOW()),
(2, 'Medium / 中',      'MEDIUM',   'mes_exc_severity', '0', 'admin', NOW()),
(3, 'High / 高',        'HIGH',     'mes_exc_severity', '0', 'admin', NOW()),
(4, 'Critical / 紧急',  'CRITICAL', 'mes_exc_severity', '0', 'admin', NOW());

-- 报工类型字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Work Report Type / 报工类型', 'mes_report_type', '0', 'admin', NOW(), 'Work Report Type Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Normal / 普通报工',    'NORMAL',    'mes_report_type', '0', 'admin', NOW()),
(2, 'Complete / 完工报工',  'COMPLETE',  'mes_report_type', '0', 'admin', NOW());

-- 数据来源字典
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Data Source / 数据来源', 'mes_data_source', '0', 'admin', NOW(), 'Data Source Options');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Manual / 手工录入',  'MANUAL', 'mes_data_source', '0', 'admin', NOW()),
(2, 'IOT / IOT采集',      'IOT',    'mes_data_source', '0', 'admin', NOW()),
(3, 'Mixed / 混合',       'MIXED',  'mes_data_source', '0', 'admin', NOW());

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 初始化完成
-- ============================================================
