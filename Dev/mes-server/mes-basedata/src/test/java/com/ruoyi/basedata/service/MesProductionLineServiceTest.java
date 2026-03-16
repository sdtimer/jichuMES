package com.ruoyi.basedata.service;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesProductionLine;
import com.ruoyi.basedata.mapper.MesEquipmentMapper;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.basedata.service.impl.MesProductionLineServiceImpl;
import com.ruoyi.common.exception.ServiceException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 生产线Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesProductionLineServiceTest
{
    @InjectMocks
    private MesProductionLineServiceImpl lineService;

    @Mock
    private MesProductionLineMapper lineMapper;

    @Mock
    private MesEquipmentMapper equipmentMapper;

    private MesProductionLine line;

    @BeforeEach
    public void setUp()
    {
        line = new MesProductionLine();
        line.setId(1L);
        line.setLineCode("PL001");
        line.setLineName("一号产线");
        line.setWorkshopId(1L);
        line.setStatus(1);
    }

    @Test
    public void testSelectLineList()
    {
        List<MesProductionLine> list = new ArrayList<>();
        list.add(line);
        when(lineMapper.selectLineList(any(MesProductionLine.class))).thenReturn(list);

        List<MesProductionLine> result = lineService.selectLineList(new MesProductionLine());
        assertEquals(1, result.size());
        assertEquals("PL001", result.get(0).getLineCode());
    }

    @Test
    public void testSelectLineById()
    {
        when(lineMapper.selectLineById(1L)).thenReturn(line);

        MesProductionLine result = lineService.selectLineById(1L);
        assertNotNull(result);
        assertEquals("一号产线", result.getLineName());
    }

    @Test
    public void testCheckLineCodeUnique_NotExists()
    {
        MesProductionLine newLine = new MesProductionLine();
        newLine.setLineCode("PL002");
        when(lineMapper.checkLineCodeUnique("PL002")).thenReturn(null);

        assertTrue(lineService.checkLineCodeUnique(newLine));
    }

    @Test
    public void testCheckLineCodeUnique_Exists()
    {
        MesProductionLine newLine = new MesProductionLine();
        newLine.setLineCode("PL001");
        when(lineMapper.checkLineCodeUnique("PL001")).thenReturn(line);

        assertFalse(lineService.checkLineCodeUnique(newLine));
    }

    @Test
    public void testCheckLineCodeUnique_UpdateSelf()
    {
        MesProductionLine updateLine = new MesProductionLine();
        updateLine.setId(1L);
        updateLine.setLineCode("PL001");
        when(lineMapper.checkLineCodeUnique("PL001")).thenReturn(line);

        assertTrue(lineService.checkLineCodeUnique(updateLine));
    }

    @Test
    public void testInsertLine()
    {
        when(lineMapper.insertLine(any(MesProductionLine.class))).thenReturn(1);
        assertEquals(1, lineService.insertLine(line));
        verify(lineMapper).insertLine(line);
    }

    @Test
    public void testDeleteLineByIds_NoChildren()
    {
        Long[] ids = {1L};
        when(equipmentMapper.countEquipmentByLineId(1L)).thenReturn(0);
        when(lineMapper.deleteLineByIds(ids)).thenReturn(1);

        assertEquals(1, lineService.deleteLineByIds(ids));
    }

    @Test
    public void testDeleteLineByIds_HasChildren()
    {
        Long[] ids = {1L};
        when(equipmentMapper.countEquipmentByLineId(1L)).thenReturn(5);
        when(lineMapper.selectLineById(1L)).thenReturn(line);

        assertThrows(ServiceException.class, () -> lineService.deleteLineByIds(ids));
    }
}
