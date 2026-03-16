package com.ruoyi.basedata.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesMaterial;
import com.ruoyi.basedata.mapper.MesMaterialMapper;
import com.ruoyi.basedata.service.impl.MesMaterialServiceImpl;
import com.ruoyi.common.exception.ServiceException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 物料Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesMaterialServiceTest
{
    @InjectMocks
    private MesMaterialServiceImpl materialService;

    @Mock
    private MesMaterialMapper materialMapper;

    private MesMaterial material;

    @BeforeEach
    public void setUp()
    {
        material = new MesMaterial();
        material.setId(1L);
        material.setMaterialCode("MAT001");
        material.setMaterialName("PVC管材-DN110");
        material.setMaterialType("PRODUCT");
        material.setSpec("DN110*3.2mm");
        material.setUnit("m");
        material.setStandardMeterWeight(new BigDecimal("1.050"));
        material.setStatus(1);
    }

    @Test
    public void testSelectMaterialList()
    {
        List<MesMaterial> list = new ArrayList<>();
        list.add(material);
        when(materialMapper.selectMaterialList(any(MesMaterial.class))).thenReturn(list);

        List<MesMaterial> result = materialService.selectMaterialList(new MesMaterial());
        assertEquals(1, result.size());
        assertEquals("MAT001", result.get(0).getMaterialCode());
    }

    @Test
    public void testSelectMaterialById()
    {
        when(materialMapper.selectMaterialById(1L)).thenReturn(material);

        MesMaterial result = materialService.selectMaterialById(1L);
        assertNotNull(result);
        assertEquals("PVC管材-DN110", result.getMaterialName());
        assertEquals("DN110*3.2mm", result.getSpec());
        assertEquals(new BigDecimal("1.050"), result.getStandardMeterWeight());
    }

    @Test
    public void testCheckMaterialCodeUnique_NotExists()
    {
        MesMaterial newMat = new MesMaterial();
        newMat.setMaterialCode("MAT002");
        when(materialMapper.checkMaterialCodeUnique("MAT002")).thenReturn(null);

        assertTrue(materialService.checkMaterialCodeUnique(newMat));
    }

    @Test
    public void testCheckMaterialCodeUnique_Exists()
    {
        MesMaterial newMat = new MesMaterial();
        newMat.setMaterialCode("MAT001");
        when(materialMapper.checkMaterialCodeUnique("MAT001")).thenReturn(material);

        assertFalse(materialService.checkMaterialCodeUnique(newMat));
    }

    @Test
    public void testCheckMaterialCodeUnique_UpdateSelf()
    {
        MesMaterial updateMat = new MesMaterial();
        updateMat.setId(1L);
        updateMat.setMaterialCode("MAT001");
        when(materialMapper.checkMaterialCodeUnique("MAT001")).thenReturn(material);

        assertTrue(materialService.checkMaterialCodeUnique(updateMat));
    }

    @Test
    public void testCheckMaterialCodeUnique_UpdateConflict()
    {
        MesMaterial updateMat = new MesMaterial();
        updateMat.setId(2L);
        updateMat.setMaterialCode("MAT001");
        when(materialMapper.checkMaterialCodeUnique("MAT001")).thenReturn(material);

        assertFalse(materialService.checkMaterialCodeUnique(updateMat));
    }

    @Test
    public void testInsertMaterial()
    {
        when(materialMapper.insertMaterial(any(MesMaterial.class))).thenReturn(1);
        assertEquals(1, materialService.insertMaterial(material));
        verify(materialMapper).insertMaterial(material);
    }

    @Test
    public void testUpdateMaterial()
    {
        when(materialMapper.updateMaterial(any(MesMaterial.class))).thenReturn(1);
        assertEquals(1, materialService.updateMaterial(material));
        verify(materialMapper).updateMaterial(material);
    }

    @Test
    public void testDeleteMaterialByIds()
    {
        Long[] ids = {1L, 2L, 3L};
        when(materialMapper.selectMaterialById(anyLong())).thenReturn(material);
        when(materialMapper.countOrderRefsByMaterialId(anyLong())).thenReturn(0);
        when(materialMapper.countWorkOrderRefsByMaterialId(anyLong())).thenReturn(0);
        when(materialMapper.deleteMaterialByIds(ids)).thenReturn(3);

        assertEquals(3, materialService.deleteMaterialByIds(ids));
    }

    @Test
    public void testDeleteMaterialByIds_WithRefsThrows()
    {
        Long[] ids = {1L};
        when(materialMapper.selectMaterialById(1L)).thenReturn(material);
        when(materialMapper.countOrderRefsByMaterialId(1L)).thenReturn(1);
        when(materialMapper.countWorkOrderRefsByMaterialId(1L)).thenReturn(0);

        assertThrows(ServiceException.class, () -> materialService.deleteMaterialByIds(ids));
    }
}
