# mes_schema_reverse 与 mes_init 结构差异摘要

本摘要基于当前数据库逆向导出脚本 `mes_schema_reverse.sql` 与基线脚本 `mes_init.sql` 自动比对生成。

## 1. 对象统计

- `mes_init.sql` 表数量：**17**
- `mes_schema_reverse.sql` 表数量：**48**
- `mes_init.sql` 视图数量：**3**
- `mes_schema_reverse.sql` 视图数量：**3**
- 逆向脚本触发器数量：**0**
- 逆向脚本存储过程数量：**0**
- 逆向脚本函数数量：**0**

## 2. 相对 mes_init 新增的表（逆向中存在）

- `QRTZ_BLOB_TRIGGERS`
- `QRTZ_CALENDARS`
- `QRTZ_CRON_TRIGGERS`
- `QRTZ_FIRED_TRIGGERS`
- `QRTZ_JOB_DETAILS`
- `QRTZ_LOCKS`
- `QRTZ_PAUSED_TRIGGER_GRPS`
- `QRTZ_SCHEDULER_STATE`
- `QRTZ_SIMPLE_TRIGGERS`
- `QRTZ_SIMPROP_TRIGGERS`
- `QRTZ_TRIGGERS`
- `gen_table`
- `gen_table_column`
- `mes_customer`
- `sys_config`
- `sys_dept`
- `sys_dict_data`
- `sys_dict_type`
- `sys_job`
- `sys_job_log`
- `sys_logininfor`
- `sys_menu`
- `sys_notice`
- `sys_oper_log`
- `sys_post`
- `sys_role`
- `sys_role_dept`
- `sys_role_menu`
- `sys_user`
- `sys_user_post`
- `sys_user_role`

## 3. 相对 mes_init 缺失的表（mes_init 中存在）

- 无

## 4. 视图差异

### 4.1 新增视图

- 无

### 4.2 缺失视图

- 无

## 5. 触发器/存储过程/函数清单（逆向结果）

### 5.1 触发器

- 无

### 5.2 存储过程

- 无

### 5.3 函数

- 无

## 6. 说明

- 逆向脚本保留了数据库实时状态（如 `AUTO_INCREMENT`、实际排序规则、`DEFINER` 信息等）。
- 若需发布到其他环境，建议按目标环境清理 `DEFINER` 与环境相关参数。

## 7. 可复用导出命令模板

```bash
mysqldump \
  -h127.0.0.1 -P3306 -u<username> -p'<password>' \
  --databases mes_liansu \
  --no-data --routines --triggers --events \
  --set-gtid-purged=OFF \
  > Dev/mes-server/sql/mes_schema_reverse.sql
```
