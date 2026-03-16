-- ============================================================
-- 联塑机器MES系统 - 基础数据初始化脚本
-- 参考: https://www.ls-extrusion.com/category-product/pipe_extrusion.html
-- Date: 2026-02-11
-- ============================================================

SET NAMES utf8mb4;

-- ============================================================
-- 1. 车间 (Workshop)
-- ============================================================
INSERT INTO mes_workshop (workshop_code, workshop_name, workshop_type, area, manager, phone, status, sort_order, create_by, create_time, remark)
VALUES
('WS002', '二号挤出车间', 'EXTRUSION', 3000.00, '李四', '13800138002', 1, 2, 'admin', sysdate(), 'HDPE/PPR/PERT管材生产车间'),
('WS003', '辅助车间', 'AUXILIARY', 800.00, '王五', '13800138003', 1, 3, 'admin', sysdate(), '混料/造粒/包装辅助车间');

-- ============================================================
-- 2. 班次 (Shift)
-- ============================================================
INSERT INTO mes_shift (shift_code, shift_name, start_time, end_time, cross_day, status, sort_order, create_by, create_time, remark)
VALUES
('S01', '早班', '08:00:00', '16:00:00', 0, 1, 1, 'admin', sysdate(), '白班 8:00-16:00'),
('S02', '中班', '16:00:00', '00:00:00', 1, 1, 2, 'admin', sysdate(), '中班 16:00-24:00'),
('S03', '晚班', '00:00:00', '08:00:00', 0, 1, 3, 'admin', sysdate(), '夜班 0:00-8:00');


-- ============================================================
-- 3. 产线 (Production Line)
-- 参考联塑机器官网管材挤出产线产品
-- ============================================================

-- 一号车间(WS001)已有: PL001-一号管材产线, PL002-挤出生产线2
-- 新增产线到一号车间
INSERT INTO mes_production_line (line_code, line_name, workshop_id, line_type, capacity, iot_enable, status, sort_order, create_by, create_time, remark)
VALUES
('PL003', 'PVC高速管材线', (SELECT id FROM mes_workshop WHERE workshop_code='WS001'), 'PIPE', 1050.00, 1, 1, 3, 'admin', sysdate(), 'PVC High Speed Pipe Line, DN16-110mm, 产能750-1050kg/h, 配备联塑FLEXCON系统'),
('PL004', 'PVC发泡芯层管线', (SELECT id FROM mes_workshop WHERE workshop_code='WS001'), 'PIPE', 500.00, 0, 1, 4, 'admin', sysdate(), 'PVC Foam Core Pipe Line, DN50-200mm, 三层共挤发泡管');

-- 二号车间产线
INSERT INTO mes_production_line (line_code, line_name, workshop_id, line_type, capacity, iot_enable, status, sort_order, create_by, create_time, remark)
VALUES
('PL005', 'HDPE大口径管材线', (SELECT id FROM mes_workshop WHERE workshop_code='WS002'), 'PIPE', 2200.00, 1, 1, 1, 'admin', sysdate(), 'Mono layer HDPE Solid Pipe Line, φ50-φ2000mm, 最大产能2200kg/h, 配备FLEXCON系统'),
('PL006', 'HDPE小口径盘管线', (SELECT id FROM mes_workshop WHERE workshop_code='WS002'), 'PIPE', 800.00, 1, 1, 2, 'admin', sysdate(), 'HDPE Small Pipe Coiling Line, φ16-φ63mm, 带自动收卷包装'),
('PL007', 'PPR双管产线', (SELECT id FROM mes_workshop WHERE workshop_code='WS002'), 'PIPE', 350.00, 0, 1, 3, 'admin', sysdate(), 'PPR Dual Solid Pipe Line, DN16-32mm, 双管同出, 带自动捆扎包装'),
('PL008', 'PERT地暖管产线', (SELECT id FROM mes_workshop WHERE workshop_code='WS002'), 'PIPE', 300.00, 0, 1, 4, 'admin', sysdate(), 'PERT Solid Pipe Line, DN16-25mm, 地暖管专用线, 带自动收卷');


-- ============================================================
-- 4. 设备 (Equipment)
-- 每条产线配备完整的挤出设备组
-- ============================================================

-- ---- PL001: 一号管材产线 补充设备 ----
INSERT IGNORE INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL001-02', 'PVC管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'KraussMaffei', 'KMH-110', 1, 2, 'admin', sysdate(), 'PVC Pipe Head, DN16-110mm'),
('EQ-PL001-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSZK-110', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL001-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSPL-6000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 6m'),
('EQ-PL001-05', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQY-110', 1, 5, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL001-06', '无屑切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQG-110', 1, 6, 'admin', sysdate(), 'Chipless Cutting Machine');

-- ---- PL002: 挤出生产线2 设备 ----
INSERT IGNORE INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL002-01', 'PVC平行双螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSSJZ-65', 1, 1, 'admin', sysdate(), 'Parallel Twin-Screw Extruder, L/D=33'),
('EQ-PL002-02', 'PVC管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSMT-200', 1, 2, 'admin', sysdate(), 'PVC Pipe Head, DN110-200mm'),
('EQ-PL002-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSZK-200', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL002-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSPL-8000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 8m'),
('EQ-PL002-05', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQY-200', 1, 5, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL002-06', '行星切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL002'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQG-200P', 1, 6, 'admin', sysdate(), 'Planetary Cutting Machine');

-- ---- PL003: PVC高速管材线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL003-01', 'PVC平行双螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSSJZ-92', 1, 1, 'admin', sysdate(), 'Parallel Twin-Screw Extruder, L/D=36, 大长径比'),
('EQ-PL003-02', 'PVC管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSMT-110', 1, 2, 'admin', sysdate(), 'PVC Pipe Head, DN16-110mm'),
('EQ-PL003-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSZK-110', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL003-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSPL-6000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 6m'),
('EQ-PL003-05', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQY-110', 1, 5, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL003-06', '无屑切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQG-110', 1, 6, 'admin', sysdate(), 'Chipless Cutting Machine'),
('EQ-PL003-07', '在线扩口机', 'SOCKETING',
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSKK-110', 1, 7, 'admin', sysdate(), 'Online Socketing Machine');

-- ---- PL004: PVC发泡芯层管线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL004-01', 'PVC主挤出机(外层)', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSSJZ-80', 1, 1, 'admin', sysdate(), 'Main Extruder for outer layer'),
('EQ-PL004-02', 'PVC辅挤出机(发泡层)', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSSJZ-65', 1, 2, 'admin', sysdate(), 'Co-Extruder for foam core layer'),
('EQ-PL004-03', 'PVC辅挤出机(内层)', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSSJZ-45', 1, 3, 'admin', sysdate(), 'Co-Extruder for inner layer'),
('EQ-PL004-04', '三层共挤模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSMT-200F', 1, 4, 'admin', sysdate(), 'Three-layer co-extrusion pipe head'),
('EQ-PL004-05', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSZK-200', 1, 5, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL004-06', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQY-200', 1, 6, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL004-07', '行星切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 'Liansu', 'LSQG-200', 1, 7, 'admin', sysdate(), 'Planetary Cutting Machine');


-- ---- PL005: HDPE大口径管材线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL005-01', 'HDPE单螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSDJ-150', 1, 1, 'admin', sysdate(), 'Single Screw Extruder, φ150mm, 大口径PE管专用'),
('EQ-PL005-02', '熔体冷却器', 'MELT_COOLER',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSRL-150', 1, 2, 'admin', sysdate(), 'Melt Cooler, 降低熔体温度提高产能'),
('EQ-PL005-03', 'HDPE管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSMT-2000H', 1, 3, 'admin', sysdate(), 'HDPE Pipe Head, φ50-φ2000mm'),
('EQ-PL005-04', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSZK-2000', 1, 4, 'admin', sysdate(), 'Vacuum Sizing Tank, 大口径专用'),
('EQ-PL005-05', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPL-12000', 1, 5, 'admin', sysdate(), 'Spray Cooling Tank, 12m, 多段冷却'),
('EQ-PL005-06', '多履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQY-2000', 1, 6, 'admin', sysdate(), 'Multi-caterpillar Haul-off Unit, 大口径管牵引'),
('EQ-PL005-07', '无屑切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQG-2000', 1, 7, 'admin', sysdate(), 'Chipless Cutting Machine, 大口径管切割'),
('EQ-PL005-08', '翻管架', 'STACKER',
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSFG-2000', 1, 8, 'admin', sysdate(), 'Pipe Tilter/Stacker');

-- ---- PL006: HDPE小口径盘管线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL006-01', 'HDPE单螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSDJ-75', 1, 1, 'admin', sysdate(), 'Single Screw Extruder, φ75mm'),
('EQ-PL006-02', 'HDPE管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSMT-63H', 1, 2, 'admin', sysdate(), 'HDPE Pipe Head, φ16-φ63mm'),
('EQ-PL006-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSZK-63', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL006-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPL-4000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 4m'),
('EQ-PL006-05', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQY-63', 1, 5, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL006-06', '计米喷码机', 'PRINTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPJ-01', 1, 6, 'admin', sysdate(), 'Meter Counter & Inkjet Printer'),
('EQ-PL006-07', '自动收卷机', 'COILER',
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSSJ-63', 1, 7, 'admin', sysdate(), 'Automatic Coiler with online packaging');


-- ---- PL007: PPR双管产线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL007-01', 'PPR单螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSDJ-65', 1, 1, 'admin', sysdate(), 'Single Screw Extruder, φ65mm, PPR专用螺杆'),
('EQ-PL007-02', 'PPR双管模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSMT-32P', 1, 2, 'admin', sysdate(), 'PPR Dual Pipe Head, DN16-32mm'),
('EQ-PL007-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSZK-32', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank, 双管定径'),
('EQ-PL007-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPL-3000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 3m'),
('EQ-PL007-05', '双管牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQY-32D', 1, 5, 'admin', sysdate(), 'Dual Pipe Haul-off Unit'),
('EQ-PL007-06', '双管切割机', 'CUTTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQG-32D', 1, 6, 'admin', sysdate(), 'Dual Pipe Cutting Machine'),
('EQ-PL007-07', '自动捆扎包装机', 'PACKING',
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSBZ-01', 1, 7, 'admin', sysdate(), 'Automatic Bundling & Packaging Machine');

-- ---- PL008: PERT地暖管产线 设备 ----
INSERT INTO mes_equipment (equip_code, equip_name, equip_type, line_id, workshop_id, brand, model, status, sort_order, create_by, create_time, remark)
VALUES
('EQ-PL008-01', 'PERT单螺杆挤出机', 'EXTRUDER',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSDJ-50', 1, 1, 'admin', sysdate(), 'Single Screw Extruder, φ50mm, PERT专用'),
('EQ-PL008-02', 'PERT管材模头', 'PIPE_HEAD',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSMT-25E', 1, 2, 'admin', sysdate(), 'PERT Pipe Head, DN16-25mm'),
('EQ-PL008-03', '真空定径水箱', 'VACUUM_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSZK-25', 1, 3, 'admin', sysdate(), 'Vacuum Sizing Tank'),
('EQ-PL008-04', '喷淋冷却水箱', 'COOLING_TANK',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPL-2000', 1, 4, 'admin', sysdate(), 'Spray Cooling Tank, 2m'),
('EQ-PL008-05', '履带牵引机', 'HAUL_OFF',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSQY-25', 1, 5, 'admin', sysdate(), 'Caterpillar Haul-off Unit'),
('EQ-PL008-06', '计米喷码机', 'PRINTER',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSPJ-02', 1, 6, 'admin', sysdate(), 'Meter Counter & Inkjet Printer'),
('EQ-PL008-07', '自动收卷机', 'COILER',
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 'Liansu', 'LSSJ-25', 1, 7, 'admin', sysdate(), 'Automatic Coiler, 地暖管收卷');


-- ============================================================
-- 5. 物料 (Material) - 各产线对应的管材产品
-- ============================================================
INSERT INTO mes_material (material_code, material_name, material_type, category, product_series, spec, unit, standard_meter_weight, status, sort_order, create_by, create_time, remark)
VALUES
-- PVC管材系列
('MAT-PVC-050', 'PVC-U排水管 DN50', 'PRODUCT', 'PVC管材', 'PVC-U排水管', 'DN50*2.0mm', 'm', 0.580, 1, 10, 'admin', sysdate(), 'PVC-U Drainage Pipe'),
('MAT-PVC-075', 'PVC-U排水管 DN75', 'PRODUCT', 'PVC管材', 'PVC-U排水管', 'DN75*2.3mm', 'm', 1.020, 1, 11, 'admin', sysdate(), 'PVC-U Drainage Pipe'),
('MAT-PVC-160', 'PVC-U排水管 DN160', 'PRODUCT', 'PVC管材', 'PVC-U排水管', 'DN160*4.0mm', 'm', 3.750, 1, 12, 'admin', sysdate(), 'PVC-U Drainage Pipe'),
('MAT-PVC-200', 'PVC-U给水管 DN200', 'PRODUCT', 'PVC管材', 'PVC-U给水管', 'DN200*6.2mm', 'm', 7.350, 1, 13, 'admin', sysdate(), 'PVC-U Water Supply Pipe, 1.0MPa'),
('MAT-PVC-315', 'PVC-U给水管 DN315', 'PRODUCT', 'PVC管材', 'PVC-U给水管', 'DN315*9.7mm', 'm', 18.200, 1, 14, 'admin', sysdate(), 'PVC-U Water Supply Pipe, 1.0MPa'),
('MAT-PVCF-110', 'PVC发泡芯层管 DN110', 'PRODUCT', 'PVC管材', 'PVC发泡管', 'DN110*4.2mm', 'm', 1.800, 1, 15, 'admin', sysdate(), 'PVC Foam Core Pipe'),
('MAT-PVCF-160', 'PVC发泡芯层管 DN160', 'PRODUCT', 'PVC管材', 'PVC发泡管', 'DN160*4.7mm', 'm', 3.100, 1, 16, 'admin', sysdate(), 'PVC Foam Core Pipe'),

-- HDPE管材系列
('MAT-HDPE-063', 'HDPE给水管 DN63', 'PRODUCT', 'HDPE管材', 'HDPE给水管', 'DN63*5.8mm SDR11', 'm', 1.030, 1, 20, 'admin', sysdate(), 'HDPE Water Supply Pipe, 1.6MPa'),
('MAT-HDPE-110', 'HDPE给水管 DN110', 'PRODUCT', 'HDPE管材', 'HDPE给水管', 'DN110*10.0mm SDR11', 'm', 3.110, 1, 21, 'admin', sysdate(), 'HDPE Water Supply Pipe, 1.6MPa'),
('MAT-HDPE-200', 'HDPE给水管 DN200', 'PRODUCT', 'HDPE管材', 'HDPE给水管', 'DN200*18.2mm SDR11', 'm', 10.300, 1, 22, 'admin', sysdate(), 'HDPE Water Supply Pipe, 1.6MPa'),
('MAT-HDPE-315', 'HDPE给水管 DN315', 'PRODUCT', 'HDPE管材', 'HDPE给水管', 'DN315*28.6mm SDR11', 'm', 25.500, 1, 23, 'admin', sysdate(), 'HDPE Water Supply Pipe, 1.6MPa'),
('MAT-HDPE-630', 'HDPE给水管 DN630', 'PRODUCT', 'HDPE管材', 'HDPE给水管', 'DN630*57.2mm SDR11', 'm', 102.000, 1, 24, 'admin', sysdate(), 'HDPE Water Supply Pipe, 1.6MPa'),
('MAT-HDPE-032C', 'HDPE盘管 DN32', 'PRODUCT', 'HDPE管材', 'HDPE盘管', 'DN32*3.0mm SDR11', 'm', 0.270, 1, 25, 'admin', sysdate(), 'HDPE Coiled Pipe, 100m/卷'),
('MAT-HDPE-050C', 'HDPE盘管 DN50', 'PRODUCT', 'HDPE管材', 'HDPE盘管', 'DN50*4.6mm SDR11', 'm', 0.650, 1, 26, 'admin', sysdate(), 'HDPE Coiled Pipe, 50m/卷'),

-- PPR管材系列
('MAT-PPR-020', 'PPR冷水管 DN20', 'PRODUCT', 'PPR管材', 'PPR冷水管', 'DN20*2.3mm S4', 'm', 0.126, 1, 30, 'admin', sysdate(), 'PPR Cold Water Pipe'),
('MAT-PPR-025', 'PPR冷水管 DN25', 'PRODUCT', 'PPR管材', 'PPR冷水管', 'DN25*2.8mm S4', 'm', 0.193, 1, 31, 'admin', sysdate(), 'PPR Cold Water Pipe'),
('MAT-PPR-032', 'PPR热水管 DN32', 'PRODUCT', 'PPR管材', 'PPR热水管', 'DN32*4.4mm S3.2', 'm', 0.376, 1, 32, 'admin', sysdate(), 'PPR Hot Water Pipe'),
('MAT-PPR-020H', 'PPR热水管 DN20', 'PRODUCT', 'PPR管材', 'PPR热水管', 'DN20*3.4mm S2.5', 'm', 0.175, 1, 33, 'admin', sysdate(), 'PPR Hot Water Pipe'),

-- PERT地暖管系列
('MAT-PERT-016', 'PERT地暖管 DN16', 'PRODUCT', 'PERT管材', 'PERT地暖管', 'DN16*2.0mm', 'm', 0.088, 1, 40, 'admin', sysdate(), 'PERT Floor Heating Pipe, 200m/卷'),
('MAT-PERT-020', 'PERT地暖管 DN20', 'PRODUCT', 'PERT管材', 'PERT地暖管', 'DN20*2.0mm', 'm', 0.113, 1, 41, 'admin', sysdate(), 'PERT Floor Heating Pipe, 200m/卷'),
('MAT-PERT-025', 'PERT地暖管 DN25', 'PRODUCT', 'PERT管材', 'PERT地暖管', 'DN25*2.5mm', 'm', 0.176, 1, 42, 'admin', sysdate(), 'PERT Floor Heating Pipe, 100m/卷'),

-- 原材料
('MAT-RAW-PVC', 'PVC树脂粉 SG-5', 'RAW', '原材料', 'PVC原料', 'SG-5型', 'kg', NULL, 1, 50, 'admin', sysdate(), 'PVC Resin Powder SG-5'),
('MAT-RAW-HDPE', 'HDPE原料 PE100', 'RAW', '原材料', 'HDPE原料', 'PE100级', 'kg', NULL, 1, 51, 'admin', sysdate(), 'HDPE Resin PE100 Grade'),
('MAT-RAW-PPR', 'PPR原料 PP-R', 'RAW', '原材料', 'PPR原料', 'PP-R共聚级', 'kg', NULL, 1, 52, 'admin', sysdate(), 'PPR Resin Copolymer Grade'),
('MAT-RAW-PERT', 'PERT原料 PE-RT', 'RAW', '原材料', 'PERT原料', 'PE-RT II型', 'kg', NULL, 1, 53, 'admin', sysdate(), 'PE-RT Type II Resin');


-- ============================================================
-- 6. 员工 (Employee)
-- ============================================================
INSERT IGNORE INTO mes_employee (emp_code, emp_name, phone, workshop_id, line_id, position, status, sort_order, create_by, create_time, remark)
VALUES
-- 一号车间员工
('EMP001', '陈大明', '13900001001',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 (SELECT id FROM mes_production_line WHERE line_code='PL001'),
 'OPERATOR', 1, 1, 'admin', sysdate(), 'PVC产线操作员'),
('EMP002', '刘建国', '13900001002',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 (SELECT id FROM mes_production_line WHERE line_code='PL003'),
 'OPERATOR', 1, 2, 'admin', sysdate(), 'PVC高速线操作员'),
('EMP003', '赵志强', '13900001003',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 (SELECT id FROM mes_production_line WHERE line_code='PL004'),
 'OPERATOR', 1, 3, 'admin', sysdate(), 'PVC发泡管线操作员'),
('EMP004', '孙伟', '13900001004',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 NULL,
 'INSPECTOR', 1, 4, 'admin', sysdate(), '一号车间质检员'),
('EMP005', '周明', '13900001005',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS001'),
 NULL,
 'SUPERVISOR', 1, 5, 'admin', sysdate(), '一号车间班组长'),

-- 二号车间员工
('EMP006', '吴强', '13900002001',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 'OPERATOR', 1, 6, 'admin', sysdate(), 'HDPE大口径线操作员'),
('EMP007', '郑海涛', '13900002002',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 (SELECT id FROM mes_production_line WHERE line_code='PL006'),
 'OPERATOR', 1, 7, 'admin', sysdate(), 'HDPE盘管线操作员'),
('EMP008', '王小龙', '13900002003',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 (SELECT id FROM mes_production_line WHERE line_code='PL007'),
 'OPERATOR', 1, 8, 'admin', sysdate(), 'PPR双管线操作员'),
('EMP009', '李军', '13900002004',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 (SELECT id FROM mes_production_line WHERE line_code='PL008'),
 'OPERATOR', 1, 9, 'admin', sysdate(), 'PERT地暖管线操作员'),
('EMP010', '黄磊', '13900002005',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 NULL,
 'INSPECTOR', 1, 10, 'admin', sysdate(), '二号车间质检员'),
('EMP011', '张伟', '13900002006',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 NULL,
 'SUPERVISOR', 1, 11, 'admin', sysdate(), '二号车间班组长'),
('EMP012', '林峰', '13900002007',
 (SELECT id FROM mes_workshop WHERE workshop_code='WS002'),
 (SELECT id FROM mes_production_line WHERE line_code='PL005'),
 'OPERATOR', 1, 12, 'admin', sysdate(), 'HDPE大口径线操作员(中班)');

