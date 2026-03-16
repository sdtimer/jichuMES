package com.ruoyi.production.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.basedata.mapper.MesMaterialMapper;
import com.ruoyi.basedata.domain.MesMaterial;
import com.ruoyi.production.domain.MesProductionOrder;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.service.impl.MesProductionOrderServiceImpl;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 生产订单 Service 单元测试（TDD: 先写测试）
 * 
 * @author liansu
 */
@ExtendWith(MockitoExtension.class)
public class MesProductionOrderServiceTest
{
    @InjectMocks
    private MesProductionOrderServiceImpl orderService;

    @Mock
    private MesProductionOrderMapper orderMapper;

    @Mock
    private MesWorkOrderMapper workOrderMapper;

    @Mock
    private MesMaterialMapper materialMapper;

    private MesProductionOrder validOrder;

    @BeforeEach
    public void setUp()
    {
        validOrder = new MesProductionOrder();
        validOrder.setOrderName("测试订单");
        validOrder.setMaterialId(1L);
        validOrder.setPlannedQty(new BigDecimal("1000"));
        validOrder.setUnit("米");

        Calendar cal = Calendar.getInstance();
        validOrder.setPlannedStart(cal.getTime());
        cal.add(Calendar.DAY_OF_MONTH, 7);
        validOrder.setPlannedEnd(cal.getTime());
    }

    // ===== 创建订单测试 =====

    @Test
    public void testCreateOrder_Success()
    {
        MesMaterial material = new MesMaterial();
        material.setId(1L);
        material.setMaterialCode("MAT001");
        material.setMaterialName("PVC管材");
        when(materialMapper.selectMaterialById(1L)).thenReturn(material);
        when(orderMapper.insertOrder(any(MesProductionOrder.class))).thenReturn(1);

        int result = orderService.createOrder(validOrder);

        assertEquals(1, result);
        assertEquals("DRAFT", validOrder.getStatus());
        assertNotNull(validOrder.getOrderCode());
        assertTrue(validOrder.getOrderCode().startsWith("PO"));
        assertEquals("MAT001", validOrder.getMaterialCode());
        assertEquals("PVC管材", validOrder.getMaterialName());
        assertEquals(BigDecimal.ZERO, validOrder.getCompletedQty());
    }

    @Test
    public void testCreateOrder_MaterialNotFound()
    {
        when(materialMapper.selectMaterialById(1L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            orderService.createOrder(validOrder);
        });
    }

    @Test
    public void testCreateOrder_InvalidQty_Zero()
    {
        validOrder.setPlannedQty(BigDecimal.ZERO);

        assertThrows(ServiceException.class, () -> {
            orderService.createOrder(validOrder);
        });
    }

    @Test
    public void testCreateOrder_InvalidQty_Negative()
    {
        validOrder.setPlannedQty(new BigDecimal("-100"));

        assertThrows(ServiceException.class, () -> {
            orderService.createOrder(validOrder);
        });
    }

    @Test
    public void testCreateOrder_InvalidQty_Null()
    {
        validOrder.setPlannedQty(null);

        assertThrows(ServiceException.class, () -> {
            orderService.createOrder(validOrder);
        });
    }

    @Test
    public void testCreateOrder_InvalidDateRange()
    {
        Calendar cal = Calendar.getInstance();
        validOrder.setPlannedEnd(cal.getTime());
        cal.add(Calendar.DAY_OF_MONTH, 7);
        validOrder.setPlannedStart(cal.getTime()); // start > end

        assertThrows(ServiceException.class, () -> {
            orderService.createOrder(validOrder);
        });
    }

    // ===== 下发订单测试 =====

    @Test
    public void testReleaseOrder_Success()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("DRAFT");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);
        when(orderMapper.updateOrder(any(MesProductionOrder.class))).thenReturn(1);

        int result = orderService.releaseOrder(1L);

        assertEquals(1, result);
        verify(orderMapper).updateOrder(argThat(o -> "RELEASED".equals(o.getStatus())));
    }

    @Test
    public void testReleaseOrder_InvalidStatus_Released()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("RELEASED");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);

        assertThrows(ServiceException.class, () -> {
            orderService.releaseOrder(1L);
        });
    }

    @Test
    public void testReleaseOrder_InvalidStatus_InProgress()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);

        assertThrows(ServiceException.class, () -> {
            orderService.releaseOrder(1L);
        });
    }

    @Test
    public void testReleaseOrder_OrderNotFound()
    {
        when(orderMapper.selectOrderById(999L)).thenReturn(null);

        assertThrows(ServiceException.class, () -> {
            orderService.releaseOrder(999L);
        });
    }

    // ===== 关闭订单测试 =====

    @Test
    public void testCloseOrder_Success()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("RELEASED");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);
        when(orderMapper.updateOrder(any(MesProductionOrder.class))).thenReturn(1);
        when(workOrderMapper.closeWorkOrdersByOrderId(1L)).thenReturn(0);

        int result = orderService.closeOrder(1L);

        assertEquals(1, result);
        verify(orderMapper).updateOrder(argThat(o -> "CLOSED".equals(o.getStatus())));
    }

    @Test
    public void testCloseOrder_CascadeCloseWorkOrders()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("IN_PROGRESS");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);
        when(orderMapper.updateOrder(any(MesProductionOrder.class))).thenReturn(1);
        when(workOrderMapper.closeWorkOrdersByOrderId(1L)).thenReturn(3);

        int result = orderService.closeOrder(1L);

        assertEquals(1, result);
        verify(workOrderMapper).closeWorkOrdersByOrderId(1L);
    }

    @Test
    public void testCloseOrder_AlreadyClosed()
    {
        MesProductionOrder existing = new MesProductionOrder();
        existing.setId(1L);
        existing.setStatus("CLOSED");
        when(orderMapper.selectOrderById(1L)).thenReturn(existing);

        assertThrows(ServiceException.class, () -> {
            orderService.closeOrder(1L);
        });
    }

    // ===== 删除订单测试 =====

    @Test
    public void testDeleteOrder_OnlyDraft()
    {
        MesProductionOrder draft = new MesProductionOrder();
        draft.setId(1L);
        draft.setStatus("DRAFT");
        when(orderMapper.selectOrderById(1L)).thenReturn(draft);
        when(orderMapper.deleteOrderByIds(new Long[]{1L})).thenReturn(1);

        int result = orderService.deleteOrderByIds(new Long[]{1L});
        assertEquals(1, result);
    }

    @Test
    public void testDeleteOrder_NonDraftThrows()
    {
        MesProductionOrder released = new MesProductionOrder();
        released.setId(1L);
        released.setStatus("RELEASED");
        released.setOrderCode("PO202602100001");
        when(orderMapper.selectOrderById(1L)).thenReturn(released);

        assertThrows(ServiceException.class, () -> {
            orderService.deleteOrderByIds(new Long[]{1L});
        });
    }
}
