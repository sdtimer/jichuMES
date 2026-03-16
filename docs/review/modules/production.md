# 生产执行模块审查报告

## 范围
- 后端：`Dev/mes-server/mes-production`
- 前端：`Dev/mes-ui/src/views/mes/production`、`Dev/mes-ui/src/api/mes/production`

## 发现问题

### [P1] 报工页面字段名与后端模型不一致，新增报工可能失败
- 证据：前端提交字段 `workOrderId`（[`report/index.vue:101`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/report/index.vue:101), [`:241`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/report/index.vue:241)）；后端接收字段为 `woId`（[`MesWorkReport.java:28`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/domain/MesWorkReport.java:28), [`MesWorkReportMapper.xml:50`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/resources/mapper/production/MesWorkReportMapper.xml:50)）。
- 复现条件：在报工页面选择工单后提交。
- 影响范围：报工提交、工单进度累计。
- 修复建议：统一为 `woId`，并加前后端契约测试。

### [P1] 工单详情拉取报工记录使用错误查询参数，详情数据可能为空
- 证据：`listReport({ workOrderId: row.id ... })`（[`workorder/index.vue:544`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/workorder/index.vue:544)），后端筛选键为 `woId`（[`MesWorkReportMapper.xml:50`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/resources/mapper/production/MesWorkReportMapper.xml:50)）。
- 复现条件：打开任意工单详情抽屉。
- 影响范围：现场看板与追溯误判。
- 修复建议：改用 `woId` 或直接调用 `/mes/production/report/wo/{woId}` API。

### [P1] 报工并发竞争：先查后改无锁，存在超计划累计风险
- 证据：先读 `completedQty` 再计算 `newTotal`（[`MesWorkReportServiceImpl.java:75`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkReportServiceImpl.java:75)）并更新（[`MesWorkReportServiceImpl.java:127`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkReportServiceImpl.java:127)）。
- 复现条件：同一工单并发提交报工。
- 影响范围：产量统计、订单完成率、结算口径。
- 修复建议：增加乐观锁版本号或 `UPDATE ... WHERE completed_qty = ?` 原子更新策略。

### [P1] 工单开工并发竞争：产线“仅一个在产工单”约束可被并发绕过
- 证据：先 `countByLineAndStatus`（[`MesWorkOrderServiceImpl.java:216`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkOrderServiceImpl.java:216)）后更新状态（[`MesWorkOrderServiceImpl.java:227`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkOrderServiceImpl.java:227)）。
- 复现条件：同产线两张 DISPATCHED 工单同时点击“开始生产”。
- 影响范围：排产约束失效、看板数据异常。
- 修复建议：事务内加锁（行锁/分布式锁）或数据库唯一约束策略。

### [P2] 生产订单编辑缺少与创建同等校验，可能写入非法计划数据
- 证据：创建时有数量与日期校验（[`MesProductionOrderServiceImpl.java:58`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesProductionOrderServiceImpl.java:58)）；更新时仅校验状态（[`MesProductionOrderServiceImpl.java:102`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesProductionOrderServiceImpl.java:102)）。
- 复现条件：草稿订单编辑为负数计划量或结束早于开始。
- 影响范围：后续工单拆分与排产逻辑。
- 修复建议：抽取统一校验方法，创建与更新共享。

### [P2] 报工筛选日期控件未映射到查询参数，用户筛选失效
- 证据：有 `queryDateRange` 控件（[`report/index.vue:49`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/report/index.vue:49)），但 `getList` 仅提交 `queryParams`，未写入 `params.beginTime/endTime`（[`report/index.vue:214`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/report/index.vue:214)）；后端实际依赖 `params.beginTime/endTime`（[`MesWorkReportMapper.xml:68`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/resources/mapper/production/MesWorkReportMapper.xml:68)）。
- 复现条件：选择日期区间后查询。
- 影响范围：统计分析准确性与导出结果。
- 修复建议：提交前将日期区间映射到后端参数结构。

### [P2] 报工数量一致性校验不足，允许 `goodQty + defectQty` 与 `outputQty` 不一致
- 证据：仅校验 `outputQty > 0` 与不超计划（[`MesWorkReportServiceImpl.java:58`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkReportServiceImpl.java:58), [`:77`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/java/com/ruoyi/production/service/impl/MesWorkReportServiceImpl.java:77)），未校验良/不良与产出关系。
- 复现条件：提交 `output=100, good=80, defect=40`。
- 影响范围：良品率和质量报表偏差。
- 修复建议：增加 `goodQty + defectQty == outputQty`（或明确业务容差规则）。

## 模块结论
- 生产模块核心状态机已具备，但并发与前后端契约一致性存在高风险点，建议先修 P1 再扩展功能。
