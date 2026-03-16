# 系统支撑模块审查报告

## 范围
- 后端：`mes-admin`、`mes-system`、`mes-framework`、`mes-common`、`mes-quartz`、`mes-generator`
- 前端：`src/utils`、权限路由与全局拦截

## 发现问题

### [P1] `/profile/**` 匿名开放，上传附件默认可被未登录访问
- 证据：安全配置将 `/profile/**` 列入匿名 GET 白名单（[`SecurityConfig.java:116`](/Users/timer/2026开发/挤出MES系统/Dev/mes-server/mes-framework/src/main/java/com/ruoyi/framework/config/SecurityConfig.java:116)）。
- 复现条件：知道文件 URL 即可直接下载。
- 影响范围：异常附件、导出结果、用户上传文件泄露风险。
- 修复建议：改为鉴权访问或签名临时 URL；至少对敏感目录拆分并收敛权限。

### [P2] 前端请求拦截器错误分支未返回 Promise，异常传播不稳定
- 证据：`request` 拦截器 error 分支调用 `Promise.reject(error)` 但未 `return`（[`request.js:70`](/Users/timer/2026开发/挤出MES系统/Dev/mes-ui/src/utils/request.js:70)）。
- 复现条件：请求配置阶段抛错（序列化/拦截逻辑异常）。
- 影响范围：调用方错误处理链不一致。
- 修复建议：改为 `return Promise.reject(error)`。

## 模块结论
- 系统层整体结构规范，但“资源暴露面”和“前端错误传播”需要尽快收敛。
