-- 异常表 line_id 索引补丁（幂等）
-- 用途：修复 mes_exception.line_id 索引漂移导致的按产线统计慢查询
SET @idx_exists := (
  SELECT COUNT(1)
  FROM information_schema.statistics
  WHERE table_schema = DATABASE()
    AND table_name = 'mes_exception'
    AND index_name = 'idx_line_id'
);
SET @ddl := IF(@idx_exists = 0,
  'ALTER TABLE mes_exception ADD INDEX idx_line_id (line_id);',
  'SELECT ''idx_line_id already exists'' AS msg;'
);
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
