# 报表模块审查报告

## 范围
- 后端：`Dev/mes-server/mes-report`
- 前端：`Dev/mes-ui/src/views/mes/report`、`Dev/mes-ui/src/api/mes/report`

## 发现问题

### [P1] 看板待处理异常统计状态值与业务状态机不一致，统计结果失真
- 证据：SQL 使用 `PENDING/PROCESSING`（[`MesReportMapper.xml:61`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:61)）；异常业务状态为 `REPORTED/ASSIGNED/HANDLING/CLOSED`（[`exception/record/index.vue:226`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/views/mes/exception/record/index.vue:226), [`mes_schema_reverse.sql:220`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/sql/mes_schema_reverse.sql:220)）。
- 复现条件：存在未关闭异常时查看 dashboard。
- 影响范围：管理看板“待处理异常数”长期偏低或为 0。
- 修复建议：统一状态字典，SQL 改为 `status IN ('REPORTED','ASSIGNED','HANDLING')`。

### [P1] 报表时间过滤普遍使用函数包裹列，难以命中时间索引
- 证据：`DATE(report_time)`/`DATE_FORMAT(report_time)` 出现在多处 where 子句（[`MesReportMapper.xml:37`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:37), [`:90`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:90), [`:125`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:125), [`:150`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/resources/mapper/report/MesReportMapper.xml:150)）。
- 复现条件：数据量上升后执行日报/月报/异常统计。
- 影响范围：慢查询与导出超时。
- 修复建议：改为范围查询（`report_time >= ? AND report_time < ?`）。

### [P2] 日期校验对非法日期“静默放行”
- 证据：`validateDateRange` 捕获异常后忽略（[`MesReportServiceImpl.java:90`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-report/src/main/java/com/ruoyi/report/service/impl/MesReportServiceImpl.java:90)）。
- 复现条件：传入错误格式日期。
- 影响范围：参数错误被掩盖，问题定位困难。
- 修复建议：非法日期直接返回 `ServiceException`。

## 模块结论
- 报表功能可用，但统计口径与性能风险并存；建议优先统一状态字典并改写时间过滤。
