package com.ruoyi.quality.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.quality.domain.MesQualityCheck;
import com.ruoyi.quality.domain.MesQualityCheckDetail;
import com.ruoyi.quality.mapper.MesQualityCheckMapper;
import com.ruoyi.quality.mapper.MesQualityCheckDetailMapper;
import com.ruoyi.quality.service.impl.MesQualityCheckServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 质检记录 Service 单元测试（TDD: 先写测试）
 * 
 * @author liansu
 */
@ExtendWith(MockitoExtension.class)
public class MesQualityCheckServiceTest
{
    @InjectMocks
    private MesQualityCheckServiceImpl qualityCheckService;

    @Mock
    private MesQualityCheckMapper checkMapper;

    @Mock
    private MesQualityCheckDetailMapper detailMapper;

    @Mock
    private MesWorkOrderMapper workOrderMapper;

    @Mock
    private com.ruoyi.quality.mapper.MesExceptionMapper exceptionMapper;

    private MesQualityCheck validCheck;
    private MesWorkOrder inProgressWorkOrder;

    @BeforeEach
    public void setUp()
    {
        inProgressWorkOrder = new MesWorkOrder();
        inProgressWorkOrder.setId(1L);
        inProgressWorkOrder.setWoCode("WO202602110001");
        inProgressWorkOrder.setStatus("IN_PROGRESS");
        inProgressWorkOrder.setMaterialId(10L);
        inProgressWorkOrder.setMaterialCode("MAT001");
        inProgressWorkOrder.setMaterialName("PVC管材");
        inProgressWorkOrder.setLineId(5L);
        inProgressWorkOrder.setLineName("产线1");

        validCheck = new MesQualityCheck();
        validCheck.setWoId(1L);
        validCheck.setCheckType("FIRST");
        validCheck.setResult("PASS");
        validCheck.setInspectorName("张三");
        validCheck.setSampleQty(5);
        validCheck.setPassQty(5);
        validCheck.setFailQty(0);
        validCheck.setCheckTime(new Date());

        List<MesQualityCheckDetail> details = new ArrayList<>();
        MesQualityCheckDetail detail = new MesQualityCheckDetail();
        detail.setItemName("外观检查");
        detail.setItemResult("PASS");
        detail.setDescription("外观良好");
        details.add(detail);
        validCheck.setDetails(details);
    }

    // ===== 创建质检记录测试 =====

    @Test
    public void testCreateCheck_Success()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(0);
        when(checkMapper.insertCheck(any(MesQualityCheck.class))).thenReturn(1);
        when(detailMapper.batchInsertDetails(anyList())).thenReturn(1);

        int result = qualityCheckService.createCheck(validCheck);

        assertEquals(1, result);
        assertNotNull(validCheck.getCheckCode());
        assertTrue(validCheck.getCheckCode().startsWith("QC"));
        assertEquals("WO202602110001", validCheck.getWoCode());
        assertEquals(10L, validCheck.getMaterialId().longValue());
        assertEquals("MAT001", validCheck.getMaterialCode());
        verify(checkMapper, times(1)).insertCheck(any(MesQualityCheck.class));
        verify(detailMapper, times(1)).batchInsertDetails(anyList());
    }

    @Test
    public void testCreateCheck_WorkOrderNotFound()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            qualityCheckService.createCheck(validCheck);
        });
    }

    @Test
    public void testCreateCheck_WorkOrderNotInProgress()
    {
        MesWorkOrder completedWo = new MesWorkOrder();
        completedWo.setId(1L);
        completedWo.setStatus("COMPLETED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(completedWo);

        assertThrows(ServiceException.class, () -> {
            qualityCheckService.createCheck(validCheck);
        });
    }

    @Test
    public void testCreateCheck_DuplicateFirstCheck()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(1);

        assertThrows(ServiceException.class, () -> {
            qualityCheckService.createCheck(validCheck);
        });
    }

    @Test
    public void testCreateCheck_InvalidCheckType()
    {
        validCheck.setCheckType("INVALID");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);

        assertThrows(ServiceException.class, () -> {
            qualityCheckService.createCheck(validCheck);
        });
    }

    @Test
    public void testCreateCheck_InvalidResult()
    {
        validCheck.setResult("INVALID");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(0);

        assertThrows(ServiceException.class, () -> {
            qualityCheckService.createCheck(validCheck);
        });
    }

    @Test
    public void testCreateCheck_FailResult_CreatesException()
    {
        validCheck.setResult("FAIL");
        validCheck.setPassQty(3);
        validCheck.setFailQty(2);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(0);
        when(checkMapper.insertCheck(any(MesQualityCheck.class))).thenReturn(1);
        when(detailMapper.batchInsertDetails(anyList())).thenReturn(1);
        when(exceptionMapper.insertException(any(com.ruoyi.quality.domain.MesException.class))).thenReturn(1);

        int result = qualityCheckService.createCheck(validCheck);

        assertEquals(1, result);
        assertEquals("FAIL", validCheck.getResult());
        verify(exceptionMapper, times(1)).insertException(any(com.ruoyi.quality.domain.MesException.class));
    }

    @Test
    public void testCreateCheck_SampleQtyMismatchThrows()
    {
        validCheck.setSampleQty(10);
        validCheck.setPassQty(8);
        validCheck.setFailQty(1);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(0);

        assertThrows(ServiceException.class, () -> qualityCheckService.createCheck(validCheck));
    }

    @Test
    public void testCreateCheck_ResultPassButFailQtyPositiveThrows()
    {
        validCheck.setResult("PASS");
        validCheck.setSampleQty(5);
        validCheck.setPassQty(4);
        validCheck.setFailQty(1);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(0);

        assertThrows(ServiceException.class, () -> qualityCheckService.createCheck(validCheck));
    }

    // ===== 查询测试 =====

    @Test
    public void testSelectCheckById_Success()
    {
        MesQualityCheck check = new MesQualityCheck();
        check.setId(1L);
        check.setCheckCode("QC202602110001");
        when(checkMapper.selectCheckById(1L)).thenReturn(check);

        MesQualityCheck result = qualityCheckService.selectCheckById(1L);

        assertNotNull(result);
        assertEquals("QC202602110001", result.getCheckCode());
    }

    @Test
    public void testSelectCheckList_Success()
    {
        List<MesQualityCheck> checks = new ArrayList<>();
        checks.add(validCheck);
        when(checkMapper.selectCheckList(any(MesQualityCheck.class))).thenReturn(checks);

        List<MesQualityCheck> result = qualityCheckService.selectCheckList(validCheck);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    public void testSelectByWoId_Success()
    {
        List<MesQualityCheck> checks = new ArrayList<>();
        checks.add(validCheck);
        when(checkMapper.selectByWoId(1L)).thenReturn(checks);

        List<MesQualityCheck> result = qualityCheckService.selectByWoId(1L);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    // ===== 统计测试 =====

    @Test
    public void testCountAll_Success()
    {
        when(checkMapper.countAll()).thenReturn(100);

        int result = qualityCheckService.countAll();

        assertEquals(100, result);
    }

    @Test
    public void testCountByResult_Pass()
    {
        when(checkMapper.countByResult("PASS")).thenReturn(85);

        int result = qualityCheckService.countByResult("PASS");

        assertEquals(85, result);
    }

    @Test
    public void testCountByResult_Fail()
    {
        when(checkMapper.countByResult("FAIL")).thenReturn(15);

        int result = qualityCheckService.countByResult("FAIL");

        assertEquals(15, result);
    }

    @Test
    public void testCountByWoAndType_Success()
    {
        when(checkMapper.countByWoAndType(1L, "FIRST")).thenReturn(1);

        int result = qualityCheckService.countByWoAndType(1L, "FIRST");

        assertEquals(1, result);
    }

    // ===== 删除测试 =====

    @Test
    public void testDeleteCheckById_Success()
    {
        when(checkMapper.deleteCheckById(1L)).thenReturn(1);

        int result = qualityCheckService.deleteCheckById(1L);

        assertEquals(1, result);
        verify(checkMapper, times(1)).deleteCheckById(1L);
    }
}
