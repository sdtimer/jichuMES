package com.ruoyi.production.service.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.basedata.domain.MesProductionLine;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.production.domain.MesProductionOrder;
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.service.IMesWorkOrderService;
import com.ruoyi.production.util.MesCodeGenerator;

/**
 * 工单 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesWorkOrderServiceImpl implements IMesWorkOrderService
{
    @Autowired
    private MesWorkOrderMapper workOrderMapper;

    @Autowired
    private MesProductionOrderMapper orderMapper;

    @Autowired
    private MesProductionLineMapper lineMapper;

    @Override
    public List<MesWorkOrder> selectWorkOrderList(MesWorkOrder workOrder)
    {
        return workOrderMapper.selectWorkOrderList(workOrder);
    }

    @Override
    public MesWorkOrder selectWorkOrderById(Long id)
    {
        return workOrderMapper.selectWorkOrderById(id);
    }

    @Override
    public List<MesWorkOrder> selectByOrderId(Long orderId)
    {
        return workOrderMapper.selectByOrderId(orderId);
    }

    @Override
    @Transactional
    public int createWorkOrder(MesWorkOrder workOrder)
    {
        // 校验订单
        MesProductionOrder order = orderMapper.selectOrderById(workOrder.getOrderId());
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"RELEASED".equals(order.getStatus()) && !"IN_PROGRESS".equals(order.getStatus()))
        {
            throw new ServiceException("只有已下发或生产中的订单才能创建工单");
        }

        // 校验工单计划数量不超过订单计划数量
        BigDecimal existingQty = workOrderMapper.sumPlannedQtyByOrderId(workOrder.getOrderId());
        if (existingQty == null)
        {
            existingQty = BigDecimal.ZERO;
        }
        BigDecimal totalQty = existingQty.add(workOrder.getPlannedQty());
        if (totalQty.compareTo(order.getPlannedQty()) > 0)
        {
            throw new ServiceException(String.format(
                "工单计划数量总和(%s)超过订单计划数量(%s)",
                totalQty.toPlainString(), order.getPlannedQty().toPlainString()));
        }

        // 自动填充订单信息
        workOrder.setOrderCode(order.getOrderCode());
        workOrder.setMaterialId(order.getMaterialId());
        workOrder.setMaterialCode(order.getMaterialCode());
        workOrder.setMaterialName(order.getMaterialName());
        workOrder.setUnit(order.getUnit());

        // 自动生成编码
        workOrder.setWoCode(MesCodeGenerator.generate("WO"));

        // 初始状态
        workOrder.setStatus("CREATED");
        workOrder.setCompletedQty(BigDecimal.ZERO);
        workOrder.setGoodQty(BigDecimal.ZERO);
        workOrder.setDefectQty(BigDecimal.ZERO);

        return workOrderMapper.insertWorkOrder(workOrder);
    }

    @Override
    public int updateWorkOrder(MesWorkOrder workOrder)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(workOrder.getId());
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"CREATED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有新建状态的工单才能修改");
        }
        return workOrderMapper.updateWorkOrder(workOrder);
    }

    @Override
    public int deleteWorkOrderByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            MesWorkOrder wo = workOrderMapper.selectWorkOrderById(id);
            if (wo == null)
            {
                throw new ServiceException("工单不存在");
            }
            if (!"CREATED".equals(wo.getStatus()))
            {
                throw new ServiceException(String.format("工单【%s】不是新建状态，不允许删除", wo.getWoCode()));
            }
        }
        return workOrderMapper.deleteWorkOrderByIds(ids);
    }

    @Override
    @Transactional
    public int dispatchWorkOrder(MesWorkOrder dispatchInfo)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(dispatchInfo.getId());
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"CREATED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有新建状态的工单才能派工");
        }

        // 校验产线
        if (dispatchInfo.getLineId() != null)
        {
            MesProductionLine line = lineMapper.selectLineById(dispatchInfo.getLineId());
            if (line == null)
            {
                throw new ServiceException("产线不存在");
            }
            if (line.getStatus() == null || line.getStatus() != 1)
            {
                throw new ServiceException("产线已停用，不能派工");
            }
            dispatchInfo.setLineName(line.getLineName());
        }

        // 更新派工信息
        MesWorkOrder update = new MesWorkOrder();
        update.setId(dispatchInfo.getId());
        update.setLineId(dispatchInfo.getLineId());
        update.setLineName(dispatchInfo.getLineName());
        update.setShiftId(dispatchInfo.getShiftId());
        update.setOperatorId(dispatchInfo.getOperatorId());
        update.setOperatorName(dispatchInfo.getOperatorName());
        update.setStatus("DISPATCHED");
        update.setDispatchTime(new Date());
        update.setDispatchBy(dispatchInfo.getDispatchBy());

        return workOrderMapper.updateWorkOrder(update);
    }

    @Override
    @Transactional
    public int recallDispatch(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"DISPATCHED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有已派工状态的工单才能撤回");
        }

        MesWorkOrder update = new MesWorkOrder();
        update.setId(id);
        update.setStatus("CREATED");
        return workOrderMapper.updateWorkOrder(update);
    }

    @Override
    @Transactional
    public int startProduction(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"DISPATCHED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有已派工状态的工单才能开始生产");
        }

        int result = workOrderMapper.startIfLineAvailable(id, existing.getLineId(), new Date());
        if (result == 0)
        {
            throw new ServiceException("开工失败：该产线已有正在生产的工单，或工单状态已变化");
        }

        // 同步更新订单状态为 IN_PROGRESS
        MesProductionOrder order = orderMapper.selectOrderById(existing.getOrderId());
        if (order != null && "RELEASED".equals(order.getStatus()))
        {
            MesProductionOrder orderUpdate = new MesProductionOrder();
            orderUpdate.setId(order.getId());
            orderUpdate.setStatus("IN_PROGRESS");
            orderUpdate.setActualStart(new Date());
            orderMapper.updateOrder(orderUpdate);
        }

        return result;
    }

    @Override
    @Transactional
    public int pauseProduction(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"IN_PROGRESS".equals(existing.getStatus()))
        {
            throw new ServiceException("只有生产中的工单才能暂停");
        }

        MesWorkOrder update = new MesWorkOrder();
        update.setId(id);
        update.setStatus("PAUSED");
        return workOrderMapper.updateWorkOrder(update);
    }

    @Override
    @Transactional
    public int resumeProduction(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"PAUSED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有暂停中的工单才能恢复");
        }

        MesWorkOrder update = new MesWorkOrder();
        update.setId(id);
        update.setStatus("IN_PROGRESS");
        return workOrderMapper.updateWorkOrder(update);
    }

    @Override
    @Transactional
    public int completeWorkOrder(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"IN_PROGRESS".equals(existing.getStatus()) && !"PAUSED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有生产中或暂停中的工单才能完工");
        }

        MesWorkOrder update = new MesWorkOrder();
        update.setId(id);
        update.setStatus("COMPLETED");
        update.setCompleteTime(new Date());
        update.setActualEnd(new Date());
        int result = workOrderMapper.updateWorkOrder(update);

        // 检查订单下所有工单是否都已完工，如果是则自动完成订单
        syncOrderCompletion(existing.getOrderId());

        return result;
    }

    @Override
    @Transactional
    public int closeWorkOrder(Long id)
    {
        MesWorkOrder existing = workOrderMapper.selectWorkOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("工单不存在");
        }
        if (!"COMPLETED".equals(existing.getStatus()))
        {
            throw new ServiceException("只有已完工的工单才能关闭");
        }

        MesWorkOrder update = new MesWorkOrder();
        update.setId(id);
        update.setStatus("CLOSED");
        return workOrderMapper.updateWorkOrder(update);
    }

    /**
     * 同步订单完工状态：当所有工单都完工时，自动完成订单
     */
    private void syncOrderCompletion(Long orderId)
    {
        List<MesWorkOrder> allWos = workOrderMapper.selectByOrderId(orderId);
        boolean allCompleted = true;
        BigDecimal totalCompleted = BigDecimal.ZERO;

        for (MesWorkOrder wo : allWos)
        {
            if (!"COMPLETED".equals(wo.getStatus()) && !"CLOSED".equals(wo.getStatus()))
            {
                allCompleted = false;
            }
            if (wo.getCompletedQty() != null)
            {
                totalCompleted = totalCompleted.add(wo.getCompletedQty());
            }
        }

        // 更新订单完成数量
        MesProductionOrder orderUpdate = new MesProductionOrder();
        orderUpdate.setId(orderId);
        orderUpdate.setCompletedQty(totalCompleted);

        if (allCompleted && !allWos.isEmpty())
        {
            orderUpdate.setStatus("COMPLETED");
            orderUpdate.setActualEnd(new Date());
        }

        orderMapper.updateOrder(orderUpdate);
    }
}
