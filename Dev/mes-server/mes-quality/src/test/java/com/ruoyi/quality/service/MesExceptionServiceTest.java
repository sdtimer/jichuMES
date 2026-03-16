package com.ruoyi.quality.service;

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
import com.ruoyi.quality.domain.MesException;
import com.ruoyi.quality.mapper.MesExceptionMapper;
import com.ruoyi.quality.service.impl.MesExceptionServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 异常管理 Service 单元测试（TDD: 先写测试）
 * 
 * @author liansu
 */
@ExtendWith(MockitoExtension.class)
public class MesExceptionServiceTest
{
    @InjectMocks
    private MesExceptionServiceImpl exceptionService;

    @Mock
    private MesExceptionMapper exceptionMapper;

    @Mock
    private MesWorkOrderMapper workOrderMapper;

    private MesException validException;
    private MesWorkOrder inProgressWorkOrder;

    @BeforeEach
    public void setUp()
    {
        inProgressWorkOrder = new MesWorkOrder();
        inProgressWorkOrder.setId(1L);
        inProgressWorkOrder.setWoCode("WO202602110001");
        inProgressWorkOrder.setStatus("IN_PROGRESS");
        inProgressWorkOrder.setLineId(5L);
        inProgressWorkOrder.setLineName("产线1");

        validException = new MesException();
        validException.setTitle("质量异常");
        validException.setExceptionType("QUALITY");
        validException.setSeverity("HIGH");
        validException.setWoId(1L);
        validException.setLineId(5L);
        validException.setDescription("产品外观不合格");
        validException.setReporterName("张三");
        validException.setReportTime(new Date());
    }

    // ===== 上报异常测试 =====

    @Test
    public void testReportException_Success()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(inProgressWorkOrder);
        when(exceptionMapper.insertException(any(MesException.class))).thenReturn(1);

        int result = exceptionService.reportException(validException);

        assertEquals(1, result);
        assertEquals("REPORTED", validException.getStatus());
        assertNotNull(validException.getExceptionCode());
        assertTrue(validException.getExceptionCode().startsWith("EXC"));
        assertEquals("WO202602110001", validException.getWoCode());
        assertEquals("产线1", validException.getLineName());
        verify(exceptionMapper, times(1)).insertException(any(MesException.class));
    }

    @Test
    public void testReportException_WithoutWorkOrder()
    {
        validException.setWoId(null);
        when(exceptionMapper.insertException(any(MesException.class))).thenReturn(1);

        int result = exceptionService.reportException(validException);

        assertEquals(1, result);
        assertEquals("REPORTED", validException.getStatus());
        assertNotNull(validException.getExceptionCode());
    }

    @Test
    public void testReportException_InvalidType()
    {
        validException.setExceptionType("INVALID");

        assertThrows(ServiceException.class, () -> {
            exceptionService.reportException(validException);
        });
    }

    @Test
    public void testReportException_InvalidSeverity()
    {
        validException.setSeverity("INVALID");

        assertThrows(ServiceException.class, () -> {
            exceptionService.reportException(validException);
        });
    }

    @Test
    public void testReportException_MissingTitle()
    {
        validException.setTitle(null);

        assertThrows(ServiceException.class, () -> {
            exceptionService.reportException(validException);
        });
    }

    // ===== 分配异常测试 =====

    @Test
    public void testAssignException_Success()
    {
        MesException reportedException = new MesException();
        reportedException.setId(1L);
        reportedException.setStatus("REPORTED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(reportedException);
        when(exceptionMapper.updateException(any(MesException.class))).thenReturn(1);

        MesException assignData = new MesException();
        assignData.setId(1L);
        assignData.setAssigneeId(10L);
        assignData.setAssigneeName("李四");

        int result = exceptionService.assignException(assignData);

        assertEquals(1, result);
        assertEquals("ASSIGNED", reportedException.getStatus());
        assertEquals(10L, reportedException.getAssigneeId().longValue());
        assertEquals("李四", reportedException.getAssigneeName());
        assertNotNull(reportedException.getAssignTime());
        verify(exceptionMapper, times(1)).updateException(any(MesException.class));
    }

    @Test
    public void testAssignException_InvalidStatus()
    {
        MesException assignedException = new MesException();
        assignedException.setId(1L);
        assignedException.setStatus("ASSIGNED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(assignedException);

        MesException assignData = new MesException();
        assignData.setId(1L);
        assignData.setAssigneeId(10L);
        assignData.setAssigneeName("李四");

        assertThrows(ServiceException.class, () -> {
            exceptionService.assignException(assignData);
        });
    }

    @Test
    public void testAssignException_NotFound()
    {
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(null);

        MesException assignData = new MesException();
        assignData.setId(1L);
        assignData.setAssigneeId(10L);
        assignData.setAssigneeName("李四");

        assertThrows(ServiceException.class, () -> {
            exceptionService.assignException(assignData);
        });
    }

    @Test
    public void testAssignException_MissingAssignee()
    {
        MesException assignData = new MesException();
        assignData.setId(1L);

        assertThrows(ServiceException.class, () -> {
            exceptionService.assignException(assignData);
        });
    }

    // ===== 处理异常测试 =====

    @Test
    public void testHandleException_Success()
    {
        MesException assignedException = new MesException();
        assignedException.setId(1L);
        assignedException.setStatus("ASSIGNED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(assignedException);
        when(exceptionMapper.updateException(any(MesException.class))).thenReturn(1);

        MesException handleData = new MesException();
        handleData.setId(1L);
        handleData.setHandleResult("已调整工艺参数");

        int result = exceptionService.handleException(handleData);

        assertEquals(1, result);
        assertEquals("HANDLING", assignedException.getStatus());
        assertEquals("已调整工艺参数", assignedException.getHandleResult());
        assertNotNull(assignedException.getHandleTime());
        verify(exceptionMapper, times(1)).updateException(any(MesException.class));
    }

    @Test
    public void testHandleException_FromHandlingStatus()
    {
        MesException handlingException = new MesException();
        handlingException.setId(1L);
        handlingException.setStatus("HANDLING");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(handlingException);
        when(exceptionMapper.updateException(any(MesException.class))).thenReturn(1);

        MesException handleData = new MesException();
        handleData.setId(1L);
        handleData.setHandleResult("继续处理中");

        int result = exceptionService.handleException(handleData);

        assertEquals(1, result);
        assertEquals("HANDLING", handlingException.getStatus());
    }

    @Test
    public void testHandleException_InvalidStatus()
    {
        MesException reportedException = new MesException();
        reportedException.setId(1L);
        reportedException.setStatus("REPORTED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(reportedException);

        MesException handleData = new MesException();
        handleData.setId(1L);
        handleData.setHandleResult("处理结果");

        assertThrows(ServiceException.class, () -> {
            exceptionService.handleException(handleData);
        });
    }

    @Test
    public void testHandleException_MissingResult()
    {
        MesException handleData = new MesException();
        handleData.setId(1L);

        assertThrows(ServiceException.class, () -> {
            exceptionService.handleException(handleData);
        });
    }

    // ===== 关闭异常测试 =====

    @Test
    public void testCloseException_Success()
    {
        MesException handlingException = new MesException();
        handlingException.setId(1L);
        handlingException.setStatus("HANDLING");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(handlingException);
        when(exceptionMapper.updateException(any(MesException.class))).thenReturn(1);

        int result = exceptionService.closeException(1L);

        assertEquals(1, result);
        assertEquals("CLOSED", handlingException.getStatus());
        assertNotNull(handlingException.getCloseTime());
        verify(exceptionMapper, times(1)).updateException(any(MesException.class));
    }

    @Test
    public void testCloseException_InvalidStatus()
    {
        MesException reportedException = new MesException();
        reportedException.setId(1L);
        reportedException.setStatus("REPORTED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(reportedException);

        assertThrows(ServiceException.class, () -> {
            exceptionService.closeException(1L);
        });
    }

    @Test
    public void testCloseException_NotFound()
    {
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            exceptionService.closeException(1L);
        });
    }

    // ===== 查询测试 =====

    @Test
    public void testSelectExceptionById_Success()
    {
        MesException exception = new MesException();
        exception.setId(1L);
        exception.setExceptionCode("EXC202602110001");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(exception);

        MesException result = exceptionService.selectExceptionById(1L);

        assertNotNull(result);
        assertEquals("EXC202602110001", result.getExceptionCode());
    }

    @Test
    public void testSelectExceptionList_Success()
    {
        List<MesException> exceptions = new ArrayList<>();
        exceptions.add(validException);
        when(exceptionMapper.selectExceptionList(any(MesException.class))).thenReturn(exceptions);

        List<MesException> result = exceptionService.selectExceptionList(validException);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    public void testCountByStatus_Reported()
    {
        when(exceptionMapper.countByStatus("REPORTED")).thenReturn(10);

        int result = exceptionService.countByStatus("REPORTED");

        assertEquals(10, result);
    }

    @Test
    public void testCountByStatus_Handling()
    {
        when(exceptionMapper.countByStatus("HANDLING")).thenReturn(5);

        int result = exceptionService.countByStatus("HANDLING");

        assertEquals(5, result);
    }

    // ===== 删除测试 =====

    @Test
    public void testDeleteExceptionById_Success()
    {
        MesException reportedException = new MesException();
        reportedException.setId(1L);
        reportedException.setStatus("REPORTED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(reportedException);
        when(exceptionMapper.deleteExceptionById(1L)).thenReturn(1);

        int result = exceptionService.deleteExceptionById(1L);

        assertEquals(1, result);
        verify(exceptionMapper, times(1)).deleteExceptionById(1L);
    }

    @Test
    public void testDeleteExceptionById_CannotDeleteAssigned()
    {
        MesException assignedException = new MesException();
        assignedException.setId(1L);
        assignedException.setStatus("ASSIGNED");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(assignedException);

        assertThrows(ServiceException.class, () -> {
            exceptionService.deleteExceptionById(1L);
        });
    }

    @Test
    public void testDeleteExceptionByIds_OnlyReported()
    {
        MesException reported1 = new MesException();
        reported1.setId(1L);
        reported1.setStatus("REPORTED");
        reported1.setExceptionCode("EXC-1");
        MesException reported2 = new MesException();
        reported2.setId(2L);
        reported2.setStatus("REPORTED");
        reported2.setExceptionCode("EXC-2");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(reported1);
        when(exceptionMapper.selectExceptionById(2L)).thenReturn(reported2);
        when(exceptionMapper.deleteExceptionByIds(new Long[] {1L, 2L})).thenReturn(2);

        int result = exceptionService.deleteExceptionByIds(new Long[] {1L, 2L});
        assertEquals(2, result);
    }

    @Test
    public void testDeleteExceptionByIds_InvalidStatusThrows()
    {
        MesException handling = new MesException();
        handling.setId(1L);
        handling.setStatus("HANDLING");
        handling.setExceptionCode("EXC-3");
        when(exceptionMapper.selectExceptionById(1L)).thenReturn(handling);

        assertThrows(ServiceException.class, () -> exceptionService.deleteExceptionByIds(new Long[] {1L}));
    }
}
