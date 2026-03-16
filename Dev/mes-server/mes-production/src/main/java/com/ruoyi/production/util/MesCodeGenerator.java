package com.ruoyi.production.util;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.ConcurrentHashMap;

/**
 * MES编码生成器
 * 规则: 前缀 + yyyyMMdd + 4位序号
 * 示例: PO202602100001, WO202602100001, WR202602100001
 * 
 * @author liansu
 */
public class MesCodeGenerator
{
    private static final ConcurrentHashMap<String, AtomicInteger> SEQUENCE_MAP = new ConcurrentHashMap<>();
    private static final ConcurrentHashMap<String, String> DATE_MAP = new ConcurrentHashMap<>();

    /**
     * 生成编码
     * 
     * @param prefix 前缀（PO/WO/WR）
     * @return 编码字符串
     */
    public static String generate(String prefix)
    {
        String dateStr = new SimpleDateFormat("yyyyMMdd").format(new Date());
        return generate(prefix, dateStr);
    }

    /**
     * 生成编码（可指定日期字符串，便于测试）
     * 
     * @param prefix 前缀
     * @param dateStr 日期字符串 yyyyMMdd
     * @return 编码字符串
     */
    public static String generate(String prefix, String dateStr)
    {
        if (prefix == null || prefix.isEmpty())
        {
            throw new IllegalArgumentException("编码前缀不能为空");
        }
        if (dateStr == null || dateStr.length() != 8)
        {
            throw new IllegalArgumentException("日期格式必须为yyyyMMdd");
        }

        String key = prefix + "_" + dateStr;

        // 检查是否跨日，如果跨日则重置序号
        String lastDate = DATE_MAP.get(prefix);
        if (lastDate == null || !lastDate.equals(dateStr))
        {
            DATE_MAP.put(prefix, dateStr);
            SEQUENCE_MAP.put(key, new AtomicInteger(0));
        }

        AtomicInteger sequence = SEQUENCE_MAP.computeIfAbsent(key, k -> new AtomicInteger(0));
        int seq = sequence.incrementAndGet();

        return String.format("%s%s%04d", prefix, dateStr, seq);
    }

    /**
     * 重置序号（用于测试）
     */
    public static void reset()
    {
        SEQUENCE_MAP.clear();
        DATE_MAP.clear();
    }
}
