# 质量与异常模块审查报告

## 范围
- 后端：`Dev/mes-server/mes-quality`
- 前端：`Dev/mes-ui/src/views/mes/quality`、`Dev/mes-ui/src/views/mes/exception`

## 发现问题

### [P1] 批量删除异常绕过状态校验，允许删除处理中/已关闭异常
- 证据：批量删除直接执行 mapper（[`MesExceptionServiceImpl.java:192`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-quality/src/main/java/com/ruoyi/quality/service/impl/MesExceptionServiceImpl.java:192)）；单条删除才校验 `REPORTED`（[`MesExceptionServiceImpl.java:207`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-quality/src/main/java/com/ruoyi/quality/service/impl/MesExceptionServiceImpl.java:207)）。
- 复现条件：调用批量删除接口传入非 `REPORTED` 状态记录。
- 影响范围：异常闭环审计链断裂。
- 修复建议：批量删除复用单条校验逻辑，或 SQL 层限制可删状态。

### [P2] 质检数量字段缺少一致性校验
- 证据：`createCheck` 仅校验类型与结果（[`MesQualityCheckServiceImpl.java:120`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-quality/src/main/java/com/ruoyi/quality/service/impl/MesQualityCheckServiceImpl.java:120)），未校验 `passQty + failQty == sampleQty`。
- 复现条件：提交 `sample=10, pass=8, fail=5`。
- 影响范围：质检合格率失真、异常触发规则偏差。
- 修复建议：服务层增加数量一致性与非负约束。

## 模块结论
- 异常状态机设计清晰，但删除控制与数据校验仍有缺口，建议先补策略一致性。
