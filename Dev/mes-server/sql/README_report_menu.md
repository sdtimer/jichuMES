# 数据分析模块菜单重建指南

## 概述

本文档说明如何删除并重新生成数据分析模块的菜单结构。

## 文件说明

- **mes_menu_report_delete.sql** - 删除现有数据分析模块菜单的脚本
- **mes_menu_report_v2.sql** - 重新生成数据分析模块菜单的脚本（V2版本）
- **mes_menu_report.sql** - 旧版本菜单脚本（已废弃，请使用V2版本）

## 菜单结构

```
数据分析 (一级菜单, order_num=5)
├── 生产看板 (order_num=1)
│   ├── 查询 (mes:report:dashboard:query)
│   └── 导出 (mes:report:dashboard:export)
├── 日产量报表 (order_num=2)
│   ├── 查询 (mes:report:daily:query)
│   └── 导出 (mes:report:daily:export)
├── 月产量报表 (order_num=3)
│   ├── 查询 (mes:report:monthly:query)
│   └── 导出 (mes:report:monthly:export)
└── 异常统计 (order_num=4)
    ├── 查询 (mes:report:exception:query)
    └── 导出 (mes:report:exception:export)
```

**统计**: 1个一级菜单 + 4个二级菜单 + 8个按钮权限 = 13条菜单记录

## 执行步骤

### 前置准备

1. **备份数据库**（强烈建议）
```sql
-- 备份菜单表
CREATE TABLE sys_menu_backup_20260213 AS SELECT * FROM sys_menu;

-- 备份角色菜单关联表
CREATE TABLE sys_role_menu_backup_20260213 AS SELECT * FROM sys_role_menu;
```

2. **确认当前环境**
```sql
-- 查看现有数据分析菜单
SELECT menu_id, menu_name, menu_type, order_num, path, perms, parent_id 
FROM sys_menu 
WHERE menu_name = '数据分析' OR parent_id IN (
    SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0
);
```

### 执行顺序

#### 步骤1: 删除现有菜单

```bash
# 方式1: 使用MySQL命令行
mysql -u root -p mes_db < mes_menu_report_delete.sql

# 方式2: 使用数据库管理工具（如Navicat、DBeaver）
# 打开 mes_menu_report_delete.sql 文件并执行
```

**预期结果**: 
- 删除"数据分析"一级菜单及所有子菜单
- 删除相关的角色-菜单关联关系
- 显示验证信息：`✓ 数据分析模块菜单已完全删除`

#### 步骤2: 创建新菜单

```bash
# 方式1: 使用MySQL命令行
mysql -u root -p mes_db < mes_menu_report_v2.sql

# 方式2: 使用数据库管理工具
# 打开 mes_menu_report_v2.sql 文件并执行
```

**预期结果**:
- 创建1个一级菜单
- 创建4个二级菜单
- 创建8个按钮权限
- 自动为admin角色分配所有权限
- 显示验证信息：菜单创建统计

#### 步骤3: 清理缓存并重启服务

```bash
# 1. 清理Redis缓存（如果使用了Redis）
redis-cli FLUSHDB

# 2. 重启后端服务
cd /Users/timer/2026开发/挤出MES系统/Dev/mes-server
mvn spring-boot:run -pl mes-admin

# 3. 重启前端服务（如果需要）
cd /Users/timer/2026开发/挤出MES系统/Dev/mes-ui
npm run dev
```

## 验证方法

### 1. 数据库验证

```sql
-- 验证菜单创建
SELECT 
    menu_name,
    menu_type,
    order_num,
    path,
    component,
    perms,
    parent_id
FROM sys_menu 
WHERE menu_name = '数据分析' 
   OR parent_id IN (SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0)
   OR parent_id IN (
       SELECT menu_id FROM sys_menu WHERE parent_id IN (
           SELECT menu_id FROM sys_menu WHERE menu_name = '数据分析' AND parent_id = 0
       )
   )
ORDER BY parent_id, order_num;

-- 验证admin角色权限
SELECT COUNT(*) AS '已分配权限数' 
FROM sys_role_menu 
WHERE menu_id IN (
    SELECT menu_id FROM sys_menu WHERE perms LIKE 'mes:report:%'
) AND role_id = 1;
```

### 2. 前端验证

1. **登录系统**
   - 使用admin账号登录
   - 如果菜单未更新，请清除浏览器缓存或使用无痕模式

2. **检查菜单显示**
   - 左侧导航栏应显示"数据分析"菜单
   - 展开后应显示4个子菜单：生产看板、日产量报表、月产量报表、异常统计

3. **测试页面访问**
   - 点击"生产看板"，应正常打开 `/report/dashboard` 页面
   - 点击"日产量报表"，应正常打开 `/report/daily` 页面
   - 点击"月产量报表"，应正常打开 `/report/monthly` 页面
   - 点击"异常统计"，应正常打开 `/report/exception` 页面

4. **测试权限控制**
   - 每个页面的"查询"和"导出"功能应正常可用
   - 如果创建了非admin角色，验证权限控制是否生效

## 故障排查

### 问题1: 菜单未显示

**可能原因**:
- 缓存未清理
- 用户未重新登录
- 角色权限未分配

**解决方法**:
```sql
-- 检查菜单是否存在
SELECT * FROM sys_menu WHERE menu_name = '数据分析';

-- 检查角色权限
SELECT * FROM sys_role_menu WHERE menu_id IN (
    SELECT menu_id FROM sys_menu WHERE perms LIKE 'mes:report:%'
);

-- 重新分配权限
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, menu_id FROM sys_menu WHERE perms LIKE 'mes:report:%'
ON DUPLICATE KEY UPDATE role_id = 1;
```

### 问题2: 页面404错误

**可能原因**:
- 前端路由配置问题
- 组件路径不匹配

**解决方法**:
- 检查 `component` 字段是否正确：`mes/report/{module}/index`
- 确认前端文件存在：`src/views/mes/report/{module}/index.vue`

### 问题3: 权限验证失败

**可能原因**:
- 权限标识不匹配
- 后端Controller注解错误

**解决方法**:
- 检查数据库中的 `perms` 字段
- 检查Controller中的 `@PreAuthorize` 注解
- 确保格式一致：`mes:report:{module}:{action}`

## 回滚方法

如果需要回滚到旧版本：

```sql
-- 恢复备份（如果已备份）
DROP TABLE sys_menu;
CREATE TABLE sys_menu AS SELECT * FROM sys_menu_backup_20260213;

DROP TABLE sys_role_menu;
CREATE TABLE sys_role_menu AS SELECT * FROM sys_role_menu_backup_20260213;

-- 或者重新执行旧版本脚本
SOURCE mes_menu_report.sql;
```

## 注意事项

1. **生产环境执行**：建议在非业务高峰期执行，并提前通知用户
2. **权限影响**：执行后所有用户需要重新登录才能看到新菜单
3. **数据完整性**：删除脚本不会影响业务数据，只删除菜单配置
4. **版本管理**：建议将SQL脚本纳入版本控制系统
5. **测试验证**：在生产环境执行前，务必在测试环境完整验证

## 技术支持

如遇到问题，请检查：
- 后端日志：`Dev/mes-server/mes-admin/logs/`
- 前端控制台：浏览器开发者工具 Console
- 数据库日志：MySQL错误日志

## 更新记录

- **2026-02-13**: V2版本创建，基于已实现功能重新生成菜单结构
- **2026-02-13**: 添加删除脚本和执行文档
