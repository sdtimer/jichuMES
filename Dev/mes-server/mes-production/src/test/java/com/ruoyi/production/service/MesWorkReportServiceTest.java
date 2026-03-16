package com.ruoyi.production.service;

import java.math.BigDecimal;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.domain.MesWorkReport;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.mapper.MesWorkReportMapper;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.service.impl.MesWorkReportServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 报工记录 Service 单元测试（TDD: 先写测试）
 * 
 * @author liansu
 */
@ExtendWith(MockitoExtension.class)
public class MesWorkReportServiceTest
{
    @InjectMocks
    private MesWorkReportServiceImpl reportService;

    @Mock
    private MesWorkReportMapper reportMapper;

    @Mock
    private MesWorkOrderMapper workOrderMapper;

    @Mock
    private MesProductionOrderMapper orderMapper;

    private MesWorkReport validReport;
    private MesWorkOrder inProgressWo;

    @BeforeEach
    public void setUp()
    {
        inProgressWo = new MesWorkOrder();
        inProgressWo.setId(1L);
        inProgressWo.setWoCode("WO202602100001");
        inProgressWo.setOrderId(10L);
        inProgressWo.setStatus("IN_PROGRESS");
        inProgressWo.setPlannedQty(new BigDecimal("1000"));
        inProgressWo.setCompletedQty(new BigDecimal("200"));
        inProgressWo.setLineId(5L);
        inProgressWo.setShiftId(1L);
        inProgressWo.setOperatorId(100L);
        inProgressWo.setOperatorName("张三");
        inProgressWo.setUnit("米");

        validReport = new MesWorkReport();
        validReport.setWoId(1L);
        validReport.setOutputQty(new BigDecimal("100"));
        validReport.setGoodQty(new BigDecimal("95"));
        validReport.setDefectQty(new BigDecimal("5"));
        validReport.setReportType("NORMAL");
        validReport.setDataSource("MANUAL");
    }

    // ===== 提交报工测试 =====

    @Test
    public void testSubmitReport_Success()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWo);
        when(reportMapper.insertReport(any(MesWorkReport.class))).thenReturn(1);
        when(workOrderMapper.increaseProgressAtomically(anyLong(), any(), any(), any(), any(), any())).thenReturn(1);

        int result = reportService.submitReport(validReport);

        assertEquals(1, result);
        assertNotNull(validReport.getReportCode());
        assertTrue(validReport.getReportCode().startsWith("WR"));
        assertNotNull(validReport.getReportTime());
        verify(workOrderMapper).increaseProgressAtomically(eq(1L),
            eq(new BigDecimal("100")), eq(new BigDecimal("95")), eq(new BigDecimal("5")),
            eq(BigDecimal.ZERO), eq(BigDecimal.ZERO));
    }

    @Test
    public void testSubmitReport_WoNotInProgress()
    {
        MesWorkOrder dispatchedWo = new MesWorkOrder();
        dispatchedWo.setId(1L);
        dispatchedWo.setStatus("DISPATCHED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(dispatchedWo);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_WoCompleted()
    {
        MesWorkOrder completedWo = new MesWorkOrder();
        completedWo.setId(1L);
        completedWo.setStatus("COMPLETED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(completedWo);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_InvalidQty_Zero()
    {
        validReport.setOutputQty(BigDecimal.ZERO);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_InvalidQty_Negative()
    {
        validReport.setOutputQty(new BigDecimal("-50"));

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_InvalidQty_Null()
    {
        validReport.setOutputQty(null);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_WoNotFound()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_ExceedPlanned()
    {
        validReport.setOutputQty(new BigDecimal("900"));
        validReport.setGoodQty(new BigDecimal("895"));
        validReport.setDefectQty(new BigDecimal("5"));
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWo);
        when(reportMapper.insertReport(any(MesWorkReport.class))).thenReturn(1);
        when(workOrderMapper.increaseProgressAtomically(anyLong(), any(), any(), any(), any(), any())).thenReturn(0);

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }

    @Test
    public void testSubmitReport_FillsAutoFields()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWo);
        when(reportMapper.insertReport(any(MesWorkReport.class))).thenReturn(1);
        when(workOrderMapper.increaseProgressAtomically(anyLong(), any(), any(), any(), any(), any())).thenReturn(1);

        reportService.submitReport(validReport);

        // 自动填充字段
        assertEquals("WO202602100001", validReport.getWoCode());
        assertEquals(5L, validReport.getLineId().longValue());
        assertEquals(1L, validReport.getShiftId().longValue());
        assertEquals(100L, validReport.getOperatorId().longValue());
        assertEquals("张三", validReport.getOperatorName());
        assertEquals("米", validReport.getUnit());
    }

    @Test
    public void testSubmitReport_GoodAndDefectNotMatchOutput()
    {
        validReport.setOutputQty(new BigDecimal("100"));
        validReport.setGoodQty(new BigDecimal("90"));
        validReport.setDefectQty(new BigDecimal("5"));

        assertThrows(ServiceException.class, () -> {
            reportService.submitReport(validReport);
        });
    }
}
