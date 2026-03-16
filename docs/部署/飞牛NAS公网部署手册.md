# 飞牛NAS公网部署手册（8081主入口 / 8443备用）

## 1. 部署目标
- 避开宿主机已占用 `8080`
- 通过容器桥接网络运行后端（`mes-admin:8080` 仅容器内可见）
- 主入口：`8081 -> mes-gateway:80`
- 备用入口：`8443 -> NPM:443`（compose backup profile）

## 2. 目录
- 编排文件：`deploy/docker-compose.prod.yml`
- 环境变量：`deploy/.env.prod`
- 网关配置：`deploy/nginx/default.conf`

## 3. 首次部署
1. 复制环境变量模板并修改强密码：
```bash
cd deploy
cp .env.prod.example .env.prod
```
2. 启动主栈：
```bash
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d --build
```
3. 初始化数据库（首次）：
- `Dev/mes-server/sql/ry_20250522.sql`
- `Dev/mes-server/sql/quartz.sql`
- `Dev/mes-server/sql/mes_init.sql`
- `Dev/mes-server/sql/mes_basedata_init.sql`

## 4. 访问
- 内网：`http://NAS_IP:8081`
- FNID：将 `sdtimer` 指向 `NAS:8081`

## 5. 备用方案（FNID主入口不可用时）
1. 启动 NPM：
```bash
cd deploy
docker compose --env-file .env.prod --profile backup -f docker-compose.prod.yml up -d npm
```
2. 打开 NPM 管理页：`http://NAS_IP:8181`
3. 在 NPM 配置 proxy host：转发到 `mes-gateway:80`
4. 将 FNID 指向 `NAS:8443`

## 6. 验收清单
- NAS 原有 `8080` 服务正常
- MES 可通过 `http://NAS_IP:8081` 打开
- `/prod-api` 请求返回 200，无跨域
- 上传文件后，重启容器文件仍存在

## 7. 运维与回滚
- 查看状态：`docker compose -f deploy/docker-compose.prod.yml ps`
- 查看日志：`docker compose -f deploy/docker-compose.prod.yml logs -f mes-admin`
- 停止：`docker compose -f deploy/docker-compose.prod.yml down`
- 回滚：切回上一版本镜像 tag 后 `up -d`
