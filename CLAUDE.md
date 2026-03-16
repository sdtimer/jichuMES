# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目简介

海外挤出MES系统 — 面向海外市场的轻量级制造执行系统，专为挤出生产线设计。基于若依(RuoYi-Vue)框架开发，支持中英双语。

产品版本：
- **基础版 (Standard)** — 核心生产管理功能，随设备销售
- **高级版 (Professional)** — 扩展模具管理、废料跟踪、OEE分析等

## 项目结构

```
Dev/
├── mes-server/          # 后端 (Spring Boot 2.x + MyBatis)
│   ├── mes-admin/       # 启动入口、Controller、配置文件
│   ├── mes-common/      # 公共工具类、常量、基类
│   ├── mes-framework/   # 安全框架、拦截器、核心配置
│   ├── mes-system/      # 若依系统模块 (用户/角色/菜单)
│   ├── mes-basedata/    # MES基础数据模块
│   ├── mes-production/  # MES生产管理模块
│   ├── mes-generator/   # 代码生成器
│   ├── mes-quartz/      # 定时任务
│   └── sql/             # 数据库脚本
└── mes-ui/              # 前端 (Vue 3 + Element Plus + Vite)
    └── src/
        ├── api/mes/     # API接口 (basedata/, production/)
        └── views/mes/   # 页面视图 (basedata/, production/)

docs/                    # 设计文档
├── 基础版/              # 基础版设计文档
├── 高级版/              # 高级版设计文档
└── 数据库增强/          # 数据库增强脚本
```

## 开发命令

### 后端 (mes-server/)

```bash
# 构建所有模块（跳过测试）
mvn clean package -DskipTests

# 启动后端服务
mvn spring-boot:run -pl mes-admin

# 构建单个模块及其依赖
mvn clean install -pl mes-common -am

# 运行测试
mvn test -pl mes-basedata
mvn test -pl mes-production
```

### 前端 (mes-ui/)

```bash
# 安装依赖
pnpm install

# 启动开发服务器 (http://localhost:80)
pnpm dev

# 生产环境构建
pnpm build:prod
```

### 数据库

- **数据库**: MySQL 8.0+，库名: `mes_liansu`
- **初始化脚本**: `Dev/mes-server/sql/`
  - `ry_20250522.sql` — 若依系统表
  - `mes_init.sql` — MES业务表
  - `mes_basedata_init.sql` — 基础数据表
  - `quartz.sql` — 定时任务表

## 架构说明

### 后端包结构

遵循若依规范，MES模块包结构：
- `com.ruoyi.basedata.*` — 基础数据模块
- `com.ruoyi.production.*` — 生产管理模块

每个模块内部结构：`domain/` → `mapper/` → `service/` → `service/impl/`

Controller 集中在 mes-admin 模块：
- `com.ruoyi.web.controller.mes.basedata.*`
- `com.ruoyi.web.controller.mes.production.*`

### 前端目录对应关系

API 和视图文件一一对应：
- `src/api/mes/basedata/workshop.js` ↔ `src/views/mes/basedata/workshop/index.vue`
- `src/api/mes/production/order.js` ↔ `src/views/mes/production/order/index.vue`

### 关键配置

- 后端端口: 8080 (`application.yml`)
- 前端代理: `/dev-api` → `http://localhost:8080`
- Redis: localhost:6379
- 国际化资源: `i18n/messages`

## MES 业务模块

### 基础数据 (mes-basedata)
| 实体 | 说明 |
|------|------|
| Workshop | 车间 |
| ProductionLine | 产线 |
| Equipment | 设备 |
| Shift | 班次 |
| Employee | 员工 |
| Material | 物料 |
| Customer | 客户 |

### 生产管理 (mes-production)
| 实体 | 说明 |
|------|------|
| ProductionOrder | 生产订单（客户订单） |
| WorkOrder | 工单（车间执行单） |
| WorkReport | 报工记录 |
