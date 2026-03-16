# 基础数据模块审查报告

## 范围
- 后端：`Dev/mes-server/mes-basedata`
- 前端：`Dev/mes-ui/src/views/mes/basedata`、`Dev/mes-ui/src/api/mes/basedata`

## 发现问题

### [P1] 物料删除缺少被引用校验，可能产生悬挂生产订单
- 证据：[`MesMaterialServiceImpl.java:59`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-basedata/src/main/java/com/ruoyi/basedata/service/impl/MesMaterialServiceImpl.java:59) 直接逻辑删除；而生产订单强依赖 `material_id`（[`mes_schema_reverse.sql:404`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_schema_reverse.sql:404)）。
- 复现条件：删除已被 `mes_production_order` 使用的物料。
- 影响范围：订单/工单列表、报表回溯、数据完整性。
- 修复建议：删除前增加 `countOrderByMaterialId` 校验；对历史数据增加巡检脚本。

### [P2] 员工删除缺少业务引用校验，可能导致工单/报工责任人失联
- 证据：[`MesEmployeeServiceImpl.java:59`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-basedata/src/main/java/com/ruoyi/basedata/service/impl/MesEmployeeServiceImpl.java:59) 直接逻辑删除。
- 复现条件：删除已绑定工单操作员的员工。
- 影响范围：追溯链路与责任人分析准确性。
- 修复建议：参照客户删除策略（[`MesCustomerServiceImpl.java:60`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-basedata/src/main/java/com/ruoyi/basedata/service/impl/MesCustomerServiceImpl.java:60)）补充引用校验。

## 模块结论
- 当前模块基础 CRUD 完整，但“删除保护”在主数据间不一致，建议优先补齐 P1。
