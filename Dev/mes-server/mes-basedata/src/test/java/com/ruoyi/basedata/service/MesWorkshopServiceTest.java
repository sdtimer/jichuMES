package com.ruoyi.basedata.service;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesWorkshop;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.basedata.mapper.MesWorkshopMapper;
import com.ruoyi.basedata.service.impl.MesWorkshopServiceImpl;
import com.ruoyi.common.exception.ServiceException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 车间Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesWorkshopServiceTest
{
    @InjectMocks
    private MesWorkshopServiceImpl workshopService;

    @Mock
    private MesWorkshopMapper workshopMapper;

    @Mock
    private MesProductionLineMapper lineMapper;

    private MesWorkshop workshop;

    @BeforeEach
    public void setUp()
    {
        workshop = new MesWorkshop();
        workshop.setId(1L);
        workshop.setWorkshopCode("WS001");
        workshop.setWorkshopName("一号车间");
        workshop.setStatus(1);
    }

    @Test
    public void testSelectWorkshopList()
    {
        List<MesWorkshop> list = new ArrayList<>();
        list.add(workshop);
        when(workshopMapper.selectWorkshopList(any(MesWorkshop.class))).thenReturn(list);

        List<MesWorkshop> result = workshopService.selectWorkshopList(new MesWorkshop());
        assertEquals(1, result.size());
        assertEquals("WS001", result.get(0).getWorkshopCode());
    }

    @Test
    public void testSelectWorkshopById()
    {
        when(workshopMapper.selectWorkshopById(1L)).thenReturn(workshop);

        MesWorkshop result = workshopService.selectWorkshopById(1L);
        assertNotNull(result);
        assertEquals("一号车间", result.getWorkshopName());
    }

    @Test
    public void testCheckWorkshopCodeUnique_NewWorkshop_CodeNotExists()
    {
        MesWorkshop newWorkshop = new MesWorkshop();
        newWorkshop.setWorkshopCode("WS002");
        when(workshopMapper.checkWorkshopCodeUnique("WS002")).thenReturn(null);

        assertTrue(workshopService.checkWorkshopCodeUnique(newWorkshop));
    }

    @Test
    public void testCheckWorkshopCodeUnique_NewWorkshop_CodeExists()
    {
        MesWorkshop newWorkshop = new MesWorkshop();
        newWorkshop.setWorkshopCode("WS001");
        when(workshopMapper.checkWorkshopCodeUnique("WS001")).thenReturn(workshop);

        assertFalse(workshopService.checkWorkshopCodeUnique(newWorkshop));
    }

    @Test
    public void testCheckWorkshopCodeUnique_UpdateSelf()
    {
        MesWorkshop updateWorkshop = new MesWorkshop();
        updateWorkshop.setId(1L);
        updateWorkshop.setWorkshopCode("WS001");
        when(workshopMapper.checkWorkshopCodeUnique("WS001")).thenReturn(workshop);

        assertTrue(workshopService.checkWorkshopCodeUnique(updateWorkshop));
    }

    @Test
    public void testCheckWorkshopCodeUnique_UpdateConflict()
    {
        MesWorkshop updateWorkshop = new MesWorkshop();
        updateWorkshop.setId(2L);
        updateWorkshop.setWorkshopCode("WS001");
        when(workshopMapper.checkWorkshopCodeUnique("WS001")).thenReturn(workshop);

        assertFalse(workshopService.checkWorkshopCodeUnique(updateWorkshop));
    }

    @Test
    public void testInsertWorkshop()
    {
        when(workshopMapper.insertWorkshop(any(MesWorkshop.class))).thenReturn(1);

        int result = workshopService.insertWorkshop(workshop);
        assertEquals(1, result);
        verify(workshopMapper, times(1)).insertWorkshop(workshop);
    }

    @Test
    public void testUpdateWorkshop()
    {
        when(workshopMapper.updateWorkshop(any(MesWorkshop.class))).thenReturn(1);

        int result = workshopService.updateWorkshop(workshop);
        assertEquals(1, result);
        verify(workshopMapper, times(1)).updateWorkshop(workshop);
    }

    @Test
    public void testDeleteWorkshopByIds_NoChildren()
    {
        Long[] ids = {1L};
        when(lineMapper.countLineByWorkshopId(1L)).thenReturn(0);
        when(workshopMapper.deleteWorkshopByIds(ids)).thenReturn(1);

        int result = workshopService.deleteWorkshopByIds(ids);
        assertEquals(1, result);
    }

    @Test
    public void testDeleteWorkshopByIds_HasChildren()
    {
        Long[] ids = {1L};
        when(lineMapper.countLineByWorkshopId(1L)).thenReturn(3);
        when(workshopMapper.selectWorkshopById(1L)).thenReturn(workshop);

        assertThrows(ServiceException.class, () -> workshopService.deleteWorkshopByIds(ids));
    }
}
