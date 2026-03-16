package com.ruoyi.production.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.basedata.domain.MesProductionLine;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.production.domain.MesProductionOrder;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.service.impl.MesWorkOrderServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 工单 Service 单元测试（TDD: 先写测试）
 * 
 * @author liansu
 */
@ExtendWith(MockitoExtension.class)
public class MesWorkOrderServiceTest
{
    @InjectMocks
    private MesWorkOrderServiceImpl workOrderService;

    @Mock
    private MesWorkOrderMapper workOrderMapper;

    @Mock
    private MesProductionOrderMapper orderMapper;

    @Mock
    private MesProductionLineMapper lineMapper;

    private MesWorkOrder validWorkOrder;
    private MesProductionOrder releasedOrder;

    @BeforeEach
    public void setUp()
    {
        releasedOrder = new MesProductionOrder();
        releasedOrder.setId(1L);
        releasedOrder.setOrderCode("PO202602100001");
        releasedOrder.setStatus("RELEASED");
        releasedOrder.setPlannedQty(new BigDecimal("1000"));
        releasedOrder.setMaterialId(10L);
        releasedOrder.setMaterialCode("MAT001");
        releasedOrder.setMaterialName("PVC管材");
        releasedOrder.setUnit("米");

        validWorkOrder = new MesWorkOrder();
        validWorkOrder.setOrderId(1L);
        validWorkOrder.setPlannedQty(new BigDecimal("500"));
    }

    // ===== 创建工单测试 =====

    @Test
    public void testCreateWorkOrder_Success()
    {
        when(orderMapper.selectOrderById(1L)).thenReturn(releasedOrder);
        when(workOrderMapper.sumPlannedQtyByOrderId(1L)).thenReturn(new BigDecimal("200"));
        when(workOrderMapper.insertWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        int result = workOrderService.createWorkOrder(validWorkOrder);

        assertEquals(1, result);
        assertEquals("CREATED", validWorkOrder.getStatus());
        assertNotNull(validWorkOrder.getWoCode());
        assertTrue(validWorkOrder.getWoCode().startsWith("WO"));
        assertEquals("PO202602100001", validWorkOrder.getOrderCode());
        assertEquals(10L, validWorkOrder.getMaterialId().longValue());
        assertEquals("MAT001", validWorkOrder.getMaterialCode());
    }

    @Test
    public void testCreateWorkOrder_OrderNotReleased()
    {
        MesProductionOrder draftOrder = new MesProductionOrder();
        draftOrder.setId(1L);
        draftOrder.setStatus("DRAFT");
        when(orderMapper.selectOrderById(1L)).thenReturn(draftOrder);

        assertThrows(ServiceException.class, () -> {
            workOrderService.createWorkOrder(validWorkOrder);
        });
    }

    @Test
    public void testCreateWorkOrder_OrderClosed()
    {
        MesProductionOrder closedOrder = new MesProductionOrder();
        closedOrder.setId(1L);
        closedOrder.setStatus("CLOSED");
        when(orderMapper.selectOrderById(1L)).thenReturn(closedOrder);

        assertThrows(ServiceException.class, () -> {
            workOrderService.createWorkOrder(validWorkOrder);
        });
    }

    @Test
    public void testCreateWorkOrder_ExceedPlannedQty()
    {
        when(orderMapper.selectOrderById(1L)).thenReturn(releasedOrder);
        // 已有工单合计800，新增500，总计1300 > 订单计划1000
        when(workOrderMapper.sumPlannedQtyByOrderId(1L)).thenReturn(new BigDecimal("800"));

        validWorkOrder.setPlannedQty(new BigDecimal("500"));

        assertThrows(ServiceException.class, () -> {
            workOrderService.createWorkOrder(validWorkOrder);
        });
    }

    @Test
    public void testCreateWorkOrder_ExactPlannedQty()
    {
        when(orderMapper.selectOrderById(1L)).thenReturn(releasedOrder);
        // 已有工单合计500，新增500，总计1000 == 订单计划1000，允许
        when(workOrderMapper.sumPlannedQtyByOrderId(1L)).thenReturn(new BigDecimal("500"));
        when(workOrderMapper.insertWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        validWorkOrder.setPlannedQty(new BigDecimal("500"));
        int result = workOrderService.createWorkOrder(validWorkOrder);
        assertEquals(1, result);
    }

    @Test
    public void testCreateWorkOrder_OrderNotFound()
    {
        when(orderMapper.selectOrderById(1L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            workOrderService.createWorkOrder(validWorkOrder);
        });
    }

    // ===== 派工测试 =====

    @Test
    public void testDispatchWorkOrder_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("CREATED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);

        MesProductionLine line = new MesProductionLine();
        line.setId(5L);
        line.setLineName("1号线");
        line.setStatus(1); // 正常
        when(lineMapper.selectLineById(5L)).thenReturn(line);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        MesWorkOrder dispatchInfo = new MesWorkOrder();
        dispatchInfo.setId(1L);
        dispatchInfo.setLineId(5L);
        dispatchInfo.setOperatorId(100L);
        dispatchInfo.setOperatorName("张三");
        dispatchInfo.setShiftId(1L);

        int result = workOrderService.dispatchWorkOrder(dispatchInfo);

        assertEquals(1, result);
        verify(workOrderMapper).updateWorkOrder(argThat(wo ->
            "DISPATCHED".equals(wo.getStatus()) &&
            wo.getLineId().equals(5L) &&
            wo.getDispatchTime() != null
        ));
    }

    @Test
    public void testDispatchWorkOrder_InvalidStatus()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("DISPATCHED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);

        MesWorkOrder dispatchInfo = new MesWorkOrder();
        dispatchInfo.setId(1L);
        dispatchInfo.setLineId(5L);

        assertThrows(ServiceException.class, () -> {
            workOrderService.dispatchWorkOrder(dispatchInfo);
        });
    }

    @Test
    public void testDispatchWorkOrder_LineDisabled()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("CREATED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);

        MesProductionLine line = new MesProductionLine();
        line.setId(5L);
        line.setStatus(0); // 停用
        when(lineMapper.selectLineById(5L)).thenReturn(line);

        MesWorkOrder dispatchInfo = new MesWorkOrder();
        dispatchInfo.setId(1L);
        dispatchInfo.setLineId(5L);

        assertThrows(ServiceException.class, () -> {
            workOrderService.dispatchWorkOrder(dispatchInfo);
        });
    }

    // ===== 撤回派工测试 =====

    @Test
    public void testRecallDispatch_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("DISPATCHED");
        existing.setLineId(5L);
        existing.setOperatorId(100L);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        int result = workOrderService.recallDispatch(1L);

        assertEquals(1, result);
        verify(workOrderMapper).updateWorkOrder(argThat(wo ->
            "CREATED".equals(wo.getStatus())
        ));
    }

    @Test
    public void testRecallDispatch_InvalidStatus()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);

        assertThrows(ServiceException.class, () -> {
            workOrderService.recallDispatch(1L);
        });
    }

    // ===== 开始生产测试 =====

    @Test
    public void testStartProduction_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("DISPATCHED");
        existing.setLineId(5L);
        existing.setOrderId(1L);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.startIfLineAvailable(eq(1L), eq(5L), any())).thenReturn(1);

        MesProductionOrder order = new MesProductionOrder();
        order.setId(1L);
        order.setStatus("RELEASED");
        when(orderMapper.selectOrderById(1L)).thenReturn(order);
        when(orderMapper.updateOrder(any(MesProductionOrder.class))).thenReturn(1);

        int result = workOrderService.startProduction(1L);
        assertEquals(1, result);
    }

    @Test
    public void testStartProduction_LineBusy()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("DISPATCHED");
        existing.setLineId(5L);
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.startIfLineAvailable(eq(1L), eq(5L), any())).thenReturn(0);

        assertThrows(ServiceException.class, () -> {
            workOrderService.startProduction(1L);
        });
    }

    // ===== 暂停/恢复测试 =====

    @Test
    public void testPauseProduction_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        int result = workOrderService.pauseProduction(1L);
        assertEquals(1, result);
        verify(workOrderMapper).updateWorkOrder(argThat(wo -> "PAUSED".equals(wo.getStatus())));
    }

    @Test
    public void testResumeProduction_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("PAUSED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        int result = workOrderService.resumeProduction(1L);
        assertEquals(1, result);
        verify(workOrderMapper).updateWorkOrder(argThat(wo -> "IN_PROGRESS".equals(wo.getStatus())));
    }

    // ===== 完工测试 =====

    @Test
    public void testCompleteWorkOrder_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        existing.setOrderId(1L);
        existing.setCompletedQty(new BigDecimal("500"));
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        // 模拟订单下所有工单都完工
        List<MesWorkOrder> allWos = new ArrayList<>();
        MesWorkOrder completedWo = new MesWorkOrder();
        completedWo.setStatus("COMPLETED");
        completedWo.setCompletedQty(new BigDecimal("500"));
        allWos.add(completedWo);
        // 当前工单也将变为COMPLETED
        MesWorkOrder currentWo = new MesWorkOrder();
        currentWo.setStatus("COMPLETED");
        currentWo.setCompletedQty(new BigDecimal("500"));
        allWos.add(currentWo);
        when(workOrderMapper.selectByOrderId(1L)).thenReturn(allWos);

        when(orderMapper.updateOrder(any(MesProductionOrder.class))).thenReturn(1);

        int result = workOrderService.completeWorkOrder(1L);
        assertEquals(1, result);
    }

    // ==================== closeWorkOrder 测试 ====================

    @Test
    public void testCloseWorkOrder_Success()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("COMPLETED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        when(workOrderMapper.updateWorkOrder(any(MesWorkOrder.class))).thenReturn(1);

        int result = workOrderService.closeWorkOrder(1L);
        assertEquals(1, result);
        verify(workOrderMapper).updateWorkOrder(argThat(wo -> "CLOSED".equals(wo.getStatus())));
    }

    @Test
    public void testCloseWorkOrder_NotFound()
    {
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(null);
        assertThrows(ServiceException.class, () -> workOrderService.closeWorkOrder(1L));
    }

    @Test
    public void testCloseWorkOrder_InvalidStatus_InProgress()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        assertThrows(ServiceException.class, () -> workOrderService.closeWorkOrder(1L));
    }

    @Test
    public void testCloseWorkOrder_InvalidStatus_Created()
    {
        MesWorkOrder existing = new MesWorkOrder();
        existing.setId(1L);
        existing.setStatus("CREATED");
        when(workOrderMapper.selectWorkOrderById(1L)).thenReturn(existing);
        assertThrows(ServiceException.class, () -> workOrderService.closeWorkOrder(1L));
    }
}
