-- ==========================================
-- 删除数据分析模块菜单及权限配置
-- 创建时间: 2026-02-13
-- 说明: 删除"数据分析"一级菜单及其所有子菜单和权限
-- ==========================================

-- 1. 获取"数据分析"一级菜单ID
SET @report_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0);

-- 2. 删除角色-菜单关联关系（包括所有子菜单和按钮权限）
DELETE FROM sys_role_menu 
WHERE menu_id IN (
    SELECT menu_id FROM sys_menu 
    WHERE menu_id = @report_parent_id 
       OR parent_id = @report_parent_id
       OR parent_id IN (
           SELECT menu_id FROM sys_menu WHERE parent_id = @report_parent_id
       )
);

-- 3. 删除按钮权限（三级菜单）
DELETE FROM sys_menu 
WHERE parent_id IN (
    SELECT menu_id FROM (
        SELECT menu_id FROM sys_menu WHERE parent_id = @report_parent_id
    ) AS temp
);

-- 4. 删除二级菜单
DELETE FROM sys_menu WHERE parent_id = @report_parent_id;

-- 5. 删除一级菜单
DELETE FROM sys_menu WHERE menu_id = @report_parent_id;

-- 验证删除结果
SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN '✓ 数据分析模块菜单已完全删除'
        ELSE CONCAT('✗ 仍有 ', COUNT(*), ' 条相关菜单记录')
    END AS deletion_status
FROM sys_menu 
WHERE menu_name = '数据分析' AND parent_id = 0
   OR parent_id IN (
       SELECT menu_id FROM (
           SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0
       ) AS temp
   );
