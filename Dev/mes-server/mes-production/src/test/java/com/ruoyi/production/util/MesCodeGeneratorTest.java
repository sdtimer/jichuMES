package com.ruoyi.production.util;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * 编码生成器单元测试
 * 
 * @author liansu
 */
public class MesCodeGeneratorTest
{
    @BeforeEach
    public void setUp()
    {
        MesCodeGenerator.reset();
    }

    @Test
    public void testGenerate_Format()
    {
        String code = MesCodeGenerator.generate("PO", "20260210");
        assertNotNull(code);
        assertTrue(code.startsWith("PO20260210"));
        assertEquals(14, code.length()); // PO(2) + yyyyMMdd(8) + seq(4) = 14
        assertEquals("PO202602100001", code);
    }

    @Test
    public void testGenerate_SequenceIncrement()
    {
        String code1 = MesCodeGenerator.generate("WO", "20260210");
        String code2 = MesCodeGenerator.generate("WO", "20260210");
        String code3 = MesCodeGenerator.generate("WO", "20260210");

        assertEquals("WO202602100001", code1);
        assertEquals("WO202602100002", code2);
        assertEquals("WO202602100003", code3);
    }

    @Test
    public void testGenerate_DifferentPrefixIndependent()
    {
        String po1 = MesCodeGenerator.generate("PO", "20260210");
        String wo1 = MesCodeGenerator.generate("WO", "20260210");
        String wr1 = MesCodeGenerator.generate("WR", "20260210");

        assertEquals("PO202602100001", po1);
        assertEquals("WO202602100001", wo1);
        assertEquals("WR202602100001", wr1);
    }

    @Test
    public void testGenerate_CrossDayReset()
    {
        String code1 = MesCodeGenerator.generate("PO", "20260210");
        String code2 = MesCodeGenerator.generate("PO", "20260210");
        assertEquals("PO202602100001", code1);
        assertEquals("PO202602100002", code2);

        // 跨日后序号重置
        String code3 = MesCodeGenerator.generate("PO", "20260211");
        assertEquals("PO202602110001", code3);
    }

    @Test
    public void testGenerate_NullPrefix()
    {
        assertThrows(IllegalArgumentException.class, () -> {
            MesCodeGenerator.generate(null, "20260210");
        });
    }

    @Test
    public void testGenerate_EmptyPrefix()
    {
        assertThrows(IllegalArgumentException.class, () -> {
            MesCodeGenerator.generate("", "20260210");
        });
    }

    @Test
    public void testGenerate_InvalidDateFormat()
    {
        assertThrows(IllegalArgumentException.class, () -> {
            MesCodeGenerator.generate("PO", "2026-02-10");
        });
    }

    @Test
    public void testGenerate_NullDate()
    {
        assertThrows(IllegalArgumentException.class, () -> {
            MesCodeGenerator.generate("PO", null);
        });
    }

    @Test
    public void testReset()
    {
        MesCodeGenerator.generate("PO", "20260210");
        MesCodeGenerator.generate("PO", "20260210");
        MesCodeGenerator.reset();
        String code = MesCodeGenerator.generate("PO", "20260210");
        assertEquals("PO202602100001", code);
    }
}
