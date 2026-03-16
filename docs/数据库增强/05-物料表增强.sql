-- ============================================================
-- 物料表增强设计
-- 用途: 增强物料表字段,支持产品系列管理和米重公差管理
-- 基于参考系统: base_materiel
-- ============================================================

-- ============================================================
-- 1. 基础版物料表增强
-- ============================================================

-- 为基础版 mes_material 表增加字段
ALTER TABLE mes_material
    -- 🔸产品系列
    ADD COLUMN product_series      VARCHAR(64)     COMMENT 'Product Series / 产品系列' AFTER category,
    
    -- 🔸米重公差上下限(质量控制关键字段)
    ADD COLUMN upper_limit          DECIMAL(10,3)   COMMENT 'Upper Limit (kg/m) / 米重上限(千克/米)' AFTER unit,
    ADD COLUMN lower_limit          DECIMAL(10,3)   COMMENT 'Lower Limit (kg/m) / 米重下限(千克/米)' AFTER upper_limit,
    
    -- 🔸标准米重
    ADD COLUMN standard_meter_weight DECIMAL(10,3)   COMMENT 'Standard Linear Density (kg/m) / 标准米重(千克/米)' AFTER lower_limit,
    
    -- 🔸包装重量
    ADD COLUMN packing_weight       DECIMAL(10,3)   COMMENT 'Packing Weight (kg) / 包装重量(千克)' AFTER standard_meter_weight,
    
    -- 物料大类(可选)
    ADD COLUMN material_broad_code  VARCHAR(64)     COMMENT 'Material Broad Code / 物料大类编码' AFTER material_type,
    ADD COLUMN material_broad       VARCHAR(128)    COMMENT 'Material Broad / 物料大类' AFTER material_broad_code,
    
    -- ERP同步相关(可选)
    ADD COLUMN erp_sync_time        DATETIME        COMMENT 'ERP Sync Time / ERP同步时间' AFTER remark,
    ADD COLUMN erp_code             VARCHAR(64)     COMMENT 'ERP Code / ERP系统物料编码' AFTER erp_sync_time;

-- 添加索引
ALTER TABLE mes_material
    ADD INDEX idx_product_series (product_series),
    ADD INDEX idx_material_broad (material_broad_code);

-- ============================================================
-- 2. 高级版物料表增强(已有管材专属字段基础上补充)
-- ============================================================

-- 高级版 mes_material 表已有字段(参考高级版设计):
-- - material_grade: 材质牌号
-- - diameter: 口径/外径
-- - wall_thickness: 壁厚
-- - pressure_class: 压力等级
-- - color: 颜色
-- - cut_length: 定尺长度
-- - linear_density: 理论线密度
-- - unit_weight: 单根理论重量

-- 为高级版增加基础版的增强字段
ALTER TABLE mes_material
    -- 产品系列(如果高级版未定义)
    ADD COLUMN IF NOT EXISTS product_series VARCHAR(64) COMMENT 'Product Series / 产品系列' AFTER category,
    
    -- 米重公差上下限
    ADD COLUMN IF NOT EXISTS upper_limit DECIMAL(10,3) COMMENT 'Upper Limit (kg/m) / 米重上限(千克/米)',
    ADD COLUMN IF NOT EXISTS lower_limit DECIMAL(10,3) COMMENT 'Lower Limit (kg/m) / 米重下限(千克/米)',
    
    -- 标准米重
    ADD COLUMN IF NOT EXISTS standard_meter_weight DECIMAL(10,3) COMMENT 'Standard Linear Density (kg/m) / 标准米重(千克/米)',
    
    -- 包装重量
    ADD COLUMN IF NOT EXISTS packing_weight DECIMAL(10,3) COMMENT 'Packing Weight (kg) / 包装重量(千克)',
    
    -- 物料大类
    ADD COLUMN IF NOT EXISTS material_broad_code VARCHAR(64) COMMENT 'Material Broad Code / 物料大类编码',
    ADD COLUMN IF NOT EXISTS material_broad VARCHAR(128) COMMENT 'Material Broad / 物料大类',
    
    -- ERP同步
    ADD COLUMN IF NOT EXISTS erp_sync_time DATETIME COMMENT 'ERP Sync Time / ERP同步时间',
    ADD COLUMN IF NOT EXISTS erp_code VARCHAR(64) COMMENT 'ERP Code / ERP系统物料编码';

-- 添加索引(如果高级版未定义)
ALTER TABLE mes_material
    ADD INDEX IF NOT EXISTS idx_product_series (product_series),
    ADD INDEX IF NOT EXISTS idx_material_broad (material_broad_code);

-- ============================================================
-- 3. 字段说明
-- ============================================================

/*
字段用途说明:

1. product_series (产品系列)
   - 用途: 产品分类管理,如"PE管材"/"PVC管材"/"PPR管材"
   - 应用: 
     * 按系列统计产量
     * 系列级别的工艺参数配置
     * 报表分析

2. upper_limit / lower_limit (米重上下限)
   - 用途: 质量控制的关键参数
   - 应用:
     * 称重时判断米重是否合格
     * 计算节约率时判定是否超标
     * 质检标准参考
   - 示例: 
     DN110 PE管, standard_meter_weight = 1.25 kg/m
     upper_limit = 1.28 kg/m (+2.4%)
     lower_limit = 1.22 kg/m (-2.4%)

3. standard_meter_weight (标准米重)
   - 用途: 理论标准值,用于节约率计算
   - 计算公式: 
     saving_rate = (standard_meter_weight - actual_meter_weight) / standard_meter_weight * 100%

4. packing_weight (包装重量)
   - 用途: 每包产品的包装物重量
   - 应用: 
     * 净重 = 毛重 - 框重 - 包装重量
     * 成本核算

5. material_broad_code / material_broad (物料大类)
   - 用途: 物料的高层级分类
   - 示例: 
     * material_broad = "管材"
     * category = "PE管"
     * product_series = "给水管"
     * material_name = "PE给水管 DN110 SDR11"

6. erp_sync_time / erp_code (ERP同步)
   - 用途: 与ERP系统集成时使用
   - erp_code: ERP系统中的物料编码(可能与MES编码不同)
   - erp_sync_time: 最后一次从ERP同步的时间

与参考系统的映射:
- product_series -> product_series
- standard_meter_weight -> standard_meter_weight
- upper_limit -> upper_limit
- lower_limit -> lower_limit
- packing_weight -> packing_weight
- material_broad_code -> materiel_broad_code
- material_broad -> materiel_broad
- erp_sync_time -> bizdate (最后修改时间)
*/

-- ============================================================
-- 4. 数据字典
-- ============================================================

-- 产品系列字典(示例,实际根据业务配置)
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Product Series / 产品系列', 'mes_product_series', '0', 'system', NOW(), 'Product Series Classification');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1,  'PE Pipe / PE管材',              'PE_PIPE',      'mes_product_series', '0', 'system', NOW()),
(2,  'PVC Pipe / PVC管材',            'PVC_PIPE',     'mes_product_series', '0', 'system', NOW()),
(3,  'PPR Pipe / PPR管材',            'PPR_PIPE',     'mes_product_series', '0', 'system', NOW()),
(4,  'Cable Duct / 线槽',             'CABLE_DUCT',   'mes_product_series', '0', 'system', NOW()),
(5,  'Corrugated Pipe / 波纹管',      'CORRUGATED',   'mes_product_series', '0', 'system', NOW()),
(6,  'Honeycomb Pipe / 蜂窝管',       'HONEYCOMB',    'mes_product_series', '0', 'system', NOW());

-- 物料大类字典(示例)
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
('Material Broad Category / 物料大类', 'mes_material_broad', '0', 'system', NOW(), 'Material Broad Category');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, status, create_by, create_time) VALUES
(1, 'Raw Material / 原材料',      'RAW_MATERIAL',    'mes_material_broad', '0', 'system', NOW()),
(2, 'Pipe / 管材',                'PIPE',            'mes_material_broad', '0', 'system', NOW()),
(3, 'Profile / 型材',             'PROFILE',         'mes_material_broad', '0', 'system', NOW()),
(4, 'Sheet / 板材',               'SHEET',           'mes_material_broad', '0', 'system', NOW()),
(5, 'Packaging / 包装材料',       'PACKAGING',       'mes_material_broad', '0', 'system', NOW());

-- ============================================================
-- 5. 示例数据
-- ============================================================

-- 示例1: PE给水管 DN110 SDR11
INSERT INTO mes_material (
    material_code, material_name, material_type, 
    material_broad_code, material_broad,
    category, product_series,
    specification, unit,
    standard_meter_weight, upper_limit, lower_limit,
    packing_weight,
    status, create_by, create_time
) VALUES (
    'MAT-PE-DN110-SDR11',
    'PE给水管 DN110 SDR11',
    'PRODUCT',
    'PIPE',
    '管材',
    'PE管',
    'PE_PIPE',
    'DN110 SDR11',
    'm',
    1.250,  -- 标准米重 1.25 kg/m
    1.280,  -- 上限 +2.4%
    1.220,  -- 下限 -2.4%
    0.015,  -- 包装重量 15g/根
    1,
    'system',
    NOW()
);

-- 示例2: PVC线槽 39x19
INSERT INTO mes_material (
    material_code, material_name, material_type, 
    material_broad_code, material_broad,
    category, product_series,
    specification, unit,
    standard_meter_weight, upper_limit, lower_limit,
    packing_weight,
    status, create_by, create_time
) VALUES (
    'MAT-PVC-DUCT-39x19',
    'PVC线槽 39x19',
    'PRODUCT',
    'PROFILE',
    '型材',
    '线槽',
    'CABLE_DUCT',
    '39mm×19mm',
    'm',
    0.180,  -- 标准米重 180g/m
    0.185,  -- 上限 +2.8%
    0.175,  -- 下限 -2.8%
    0.010,  -- 包装重量 10g/根
    1,
    'system',
    NOW()
);

-- 示例3: 原材料 PE100颗粒
INSERT INTO mes_material (
    material_code, material_name, material_type, 
    material_broad_code, material_broad,
    category, product_series,
    specification, unit,
    status, create_by, create_time
) VALUES (
    'MAT-RAW-PE100',
    'PE100树脂颗粒',
    'RAW',
    'RAW_MATERIAL',
    '原材料',
    'PE树脂',
    NULL,
    'PE100',
    'kg',
    1,
    'system',
    NOW()
);

-- ============================================================
-- 6. 数据迁移脚本(可选)
-- ============================================================

/*
如果已有物料数据,需要补充新字段的值:

-- 1. 根据规格推算标准米重(需要业务逻辑或查询参考数据)
UPDATE mes_material m
SET 
    standard_meter_weight = (
        -- 这里需要根据实际业务规则计算
        -- 示例: 从参考表查询或使用公式计算
        SELECT base_standard_meter_weight 
        FROM reference_table 
        WHERE reference_table.spec = m.specification
    )
WHERE m.material_type = 'PRODUCT' AND m.standard_meter_weight IS NULL;

-- 2. 根据标准米重设置公差(示例: ±2.5%)
UPDATE mes_material
SET 
    upper_limit = standard_meter_weight * 1.025,
    lower_limit = standard_meter_weight * 0.975
WHERE standard_meter_weight IS NOT NULL 
  AND (upper_limit IS NULL OR lower_limit IS NULL);

-- 3. 根据物料类别设置产品系列
UPDATE mes_material
SET product_series = CASE
    WHEN category LIKE '%PE%' THEN 'PE_PIPE'
    WHEN category LIKE '%PVC%' THEN 'PVC_PIPE'
    WHEN category LIKE '%PPR%' THEN 'PPR_PIPE'
    WHEN category LIKE '%线槽%' THEN 'CABLE_DUCT'
    ELSE NULL
END
WHERE product_series IS NULL AND material_type = 'PRODUCT';

-- 4. 设置物料大类
UPDATE mes_material
SET 
    material_broad_code = CASE
        WHEN material_type = 'RAW' THEN 'RAW_MATERIAL'
        WHEN material_type = 'PRODUCT' AND category LIKE '%管%' THEN 'PIPE'
        WHEN material_type = 'PRODUCT' AND category LIKE '%型材%' THEN 'PROFILE'
        ELSE NULL
    END,
    material_broad = CASE
        WHEN material_type = 'RAW' THEN '原材料'
        WHEN material_type = 'PRODUCT' AND category LIKE '%管%' THEN '管材'
        WHEN material_type = 'PRODUCT' AND category LIKE '%型材%' THEN '型材'
        ELSE NULL
    END
WHERE material_broad_code IS NULL;
*/

-- ============================================================
-- 7. 视图增强(可选)
-- ============================================================

-- 物料信息增强视图
CREATE OR REPLACE VIEW v_material_enhanced AS
SELECT 
    m.id,
    m.material_code,
    m.material_name,
    m.material_type,
    m.material_broad_code,
    m.material_broad,
    m.category,
    m.product_series,
    m.specification,
    m.unit,
    m.standard_meter_weight,
    m.upper_limit,
    m.lower_limit,
    m.packing_weight,
    -- 计算公差百分比
    CASE 
        WHEN m.standard_meter_weight > 0 THEN
            ROUND((m.upper_limit - m.standard_meter_weight) / m.standard_meter_weight * 100, 2)
        ELSE NULL
    END AS upper_tolerance_percent,
    CASE 
        WHEN m.standard_meter_weight > 0 THEN
            ROUND((m.standard_meter_weight - m.lower_limit) / m.standard_meter_weight * 100, 2)
        ELSE NULL
    END AS lower_tolerance_percent,
    m.status,
    m.create_time,
    m.update_time
FROM mes_material m
WHERE m.del_flag = 0;

-- ============================================================
-- 8. 示例查询
-- ============================================================

-- 查询某产品系列的所有物料
-- SELECT * FROM mes_material
-- WHERE product_series = 'PE_PIPE' AND status = 1 AND del_flag = 0
-- ORDER BY material_code;

-- 查询标准米重在某范围的物料
-- SELECT material_code, material_name, standard_meter_weight, upper_limit, lower_limit
-- FROM mes_material
-- WHERE standard_meter_weight BETWEEN 1.0 AND 2.0
--   AND material_type = 'PRODUCT'
--   AND del_flag = 0;

-- 统计各产品系列的物料数量
-- SELECT 
--     product_series,
--     COUNT(*) AS material_count,
--     AVG(standard_meter_weight) AS avg_meter_weight
-- FROM mes_material
-- WHERE material_type = 'PRODUCT' AND del_flag = 0
-- GROUP BY product_series;

-- 查询需要补充公差信息的物料
-- SELECT material_code, material_name, standard_meter_weight
-- FROM mes_material
-- WHERE standard_meter_weight IS NOT NULL
--   AND (upper_limit IS NULL OR lower_limit IS NULL)
--   AND del_flag = 0;
