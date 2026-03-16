package com.ruoyi.basedata.service;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesShift;
import com.ruoyi.basedata.mapper.MesShiftMapper;
import com.ruoyi.basedata.service.impl.MesShiftServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 班次Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesShiftServiceTest
{
    @InjectMocks
    private MesShiftServiceImpl shiftService;

    @Mock
    private MesShiftMapper shiftMapper;

    private MesShift shift;

    @BeforeEach
    public void setUp()
    {
        shift = new MesShift();
        shift.setId(1L);
        shift.setShiftCode("SHIFT_A");
        shift.setShiftName("早班");
        shift.setStartTime("08:00:00");
        shift.setEndTime("16:00:00");
        shift.setCrossDay(0);
        shift.setStatus(1);
    }

    @Test
    public void testSelectShiftList()
    {
        List<MesShift> list = new ArrayList<>();
        list.add(shift);
        when(shiftMapper.selectShiftList(any(MesShift.class))).thenReturn(list);

        List<MesShift> result = shiftService.selectShiftList(new MesShift());
        assertEquals(1, result.size());
        assertEquals("SHIFT_A", result.get(0).getShiftCode());
    }

    @Test
    public void testSelectShiftAll()
    {
        List<MesShift> list = new ArrayList<>();
        list.add(shift);
        when(shiftMapper.selectShiftAll()).thenReturn(list);

        List<MesShift> result = shiftService.selectShiftAll();
        assertEquals(1, result.size());
    }

    @Test
    public void testSelectShiftById()
    {
        when(shiftMapper.selectShiftById(1L)).thenReturn(shift);

        MesShift result = shiftService.selectShiftById(1L);
        assertNotNull(result);
        assertEquals("早班", result.getShiftName());
        assertEquals("08:00:00", result.getStartTime());
    }

    @Test
    public void testCheckShiftCodeUnique_NotExists()
    {
        MesShift newShift = new MesShift();
        newShift.setShiftCode("SHIFT_B");
        when(shiftMapper.checkShiftCodeUnique("SHIFT_B")).thenReturn(null);

        assertTrue(shiftService.checkShiftCodeUnique(newShift));
    }

    @Test
    public void testCheckShiftCodeUnique_Exists()
    {
        MesShift newShift = new MesShift();
        newShift.setShiftCode("SHIFT_A");
        when(shiftMapper.checkShiftCodeUnique("SHIFT_A")).thenReturn(shift);

        assertFalse(shiftService.checkShiftCodeUnique(newShift));
    }

    @Test
    public void testCheckShiftCodeUnique_UpdateSelf()
    {
        MesShift updateShift = new MesShift();
        updateShift.setId(1L);
        updateShift.setShiftCode("SHIFT_A");
        when(shiftMapper.checkShiftCodeUnique("SHIFT_A")).thenReturn(shift);

        assertTrue(shiftService.checkShiftCodeUnique(updateShift));
    }

    @Test
    public void testInsertShift()
    {
        when(shiftMapper.insertShift(any(MesShift.class))).thenReturn(1);
        assertEquals(1, shiftService.insertShift(shift));
        verify(shiftMapper).insertShift(shift);
    }

    @Test
    public void testDeleteShiftByIds()
    {
        Long[] ids = {1L};
        when(shiftMapper.deleteShiftByIds(ids)).thenReturn(1);

        assertEquals(1, shiftService.deleteShiftByIds(ids));
    }
}
