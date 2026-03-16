# 跨模块联调与数据层审查报告

## 范围
- API 契约一致性
- 状态字典一致性
- SQL 与索引匹配
- 前后端筛选参数一致性

## 发现问题

### [P1] 数据库结构脚本存在索引漂移：`mes_exception.line_id` 索引丢失
- 证据：初始化脚本有 `idx_exc_line`（[`mes_init.sql:414`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_init.sql:414)），逆向脚本无对应索引（[`mes_schema_reverse.sql:229`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_schema_reverse.sql:229) 到 [`:233`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_schema_reverse.sql:233)）。
- 复现条件：按 `line_id` 聚合异常统计。
- 影响范围：异常看板和报表性能。
- 修复建议：补齐迁移脚本并纳入 schema diff 检查。

### [P1] 前后端查询参数命名不一致（`workOrderId` vs `woId`）
- 证据：前端多处传 `workOrderId`（[`report/index.vue:241`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/report/index.vue:241), [`workorder/index.vue:544`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/production/workorder/index.vue:544)）；后端 mapper 仅识别 `woId`（[`MesWorkReportMapper.xml:50`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-production/src/main/resources/mapper/production/MesWorkReportMapper.xml:50)）。
- 复现条件：从工单详情查看报工、提交报工。
- 影响范围：页面展示与写入正确性。
- 修复建议：定义统一 API DTO 并生成前端类型声明。

### [P2] 状态字典缺少单一来源，已出现报表与业务状态不一致
- 证据：报表 SQL 使用 `PENDING/PROCESSING`（[`MesReportMapper.xml:61`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:61)），业务与前端状态使用 `REPORTED/ASSIGNED/HANDLING/CLOSED`（[`exception/record/index.vue:226`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/exception/record/index.vue:226)）。
- 复现条件：异常统计和明细联查。
- 影响范围：口径不一致、联调成本上升。
- 修复建议：抽出共享枚举（后端常量 + 前端字典）并加契约测试。

## 模块结论
- 跨模块问题核心在“契约未收敛”。建议在整改阶段先补统一字典与参数规范。

## 整改结果（2026-02-27）
- `mes_exception.line_id` 索引已在逆向脚本补齐，并新增幂等迁移脚本：[`mes_exception_line_id_index_patch.sql`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_exception_line_id_index_patch.sql)。
- 报工参数契约已统一为 `woId`（报工提交、工单详情报工查询、执行页快捷报工已同步）。
- 异常状态统计口径已统一为 `REPORTED/ASSIGNED/HANDLING`。
