package com.ruoyi.basedata.service;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesEquipment;
import com.ruoyi.basedata.mapper.MesEquipmentMapper;
import com.ruoyi.basedata.service.impl.MesEquipmentServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 设备Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesEquipmentServiceTest
{
    @InjectMocks
    private MesEquipmentServiceImpl equipmentService;

    @Mock
    private MesEquipmentMapper equipmentMapper;

    private MesEquipment equipment;

    @BeforeEach
    public void setUp()
    {
        equipment = new MesEquipment();
        equipment.setId(1L);
        equipment.setEquipCode("EQ001");
        equipment.setEquipName("一号挤出机");
        equipment.setEquipType("EXTRUDER");
        equipment.setStatus(1);
    }

    @Test
    public void testSelectEquipmentList()
    {
        List<MesEquipment> list = new ArrayList<>();
        list.add(equipment);
        when(equipmentMapper.selectEquipmentList(any(MesEquipment.class))).thenReturn(list);

        List<MesEquipment> result = equipmentService.selectEquipmentList(new MesEquipment());
        assertEquals(1, result.size());
        assertEquals("EQ001", result.get(0).getEquipCode());
    }

    @Test
    public void testSelectEquipmentById()
    {
        when(equipmentMapper.selectEquipmentById(1L)).thenReturn(equipment);

        MesEquipment result = equipmentService.selectEquipmentById(1L);
        assertNotNull(result);
        assertEquals("一号挤出机", result.getEquipName());
    }

    @Test
    public void testCheckEquipCodeUnique_NotExists()
    {
        MesEquipment newEquip = new MesEquipment();
        newEquip.setEquipCode("EQ002");
        when(equipmentMapper.checkEquipCodeUnique("EQ002")).thenReturn(null);

        assertTrue(equipmentService.checkEquipCodeUnique(newEquip));
    }

    @Test
    public void testCheckEquipCodeUnique_Exists()
    {
        MesEquipment newEquip = new MesEquipment();
        newEquip.setEquipCode("EQ001");
        when(equipmentMapper.checkEquipCodeUnique("EQ001")).thenReturn(equipment);

        assertFalse(equipmentService.checkEquipCodeUnique(newEquip));
    }

    @Test
    public void testCheckEquipCodeUnique_UpdateSelf()
    {
        MesEquipment updateEquip = new MesEquipment();
        updateEquip.setId(1L);
        updateEquip.setEquipCode("EQ001");
        when(equipmentMapper.checkEquipCodeUnique("EQ001")).thenReturn(equipment);

        assertTrue(equipmentService.checkEquipCodeUnique(updateEquip));
    }

    @Test
    public void testInsertEquipment()
    {
        when(equipmentMapper.insertEquipment(any(MesEquipment.class))).thenReturn(1);
        assertEquals(1, equipmentService.insertEquipment(equipment));
        verify(equipmentMapper).insertEquipment(equipment);
    }

    @Test
    public void testUpdateEquipment()
    {
        when(equipmentMapper.updateEquipment(any(MesEquipment.class))).thenReturn(1);
        assertEquals(1, equipmentService.updateEquipment(equipment));
        verify(equipmentMapper).updateEquipment(equipment);
    }

    @Test
    public void testDeleteEquipmentByIds()
    {
        Long[] ids = {1L, 2L};
        when(equipmentMapper.deleteEquipmentByIds(ids)).thenReturn(2);

        assertEquals(2, equipmentService.deleteEquipmentByIds(ids));
    }
}
