package com.ruoyi.production.service.impl;

import java.math.BigDecimal;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.basedata.domain.MesMaterial;
import com.ruoyi.basedata.mapper.MesMaterialMapper;
import com.ruoyi.production.domain.MesProductionOrder;
import com.ruoyi.production.mapper.MesProductionOrderMapper;
import com.ruoyi.production.mapper.MesWorkOrderMapper;
import com.ruoyi.production.service.IMesProductionOrderService;
import com.ruoyi.production.util.MesCodeGenerator;

/**
 * 生产订单 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesProductionOrderServiceImpl implements IMesProductionOrderService
{
    @Autowired
    private MesProductionOrderMapper orderMapper;

    @Autowired
    private MesWorkOrderMapper workOrderMapper;

    @Autowired
    private MesMaterialMapper materialMapper;

    @Override
    public List<MesProductionOrder> selectOrderList(MesProductionOrder order)
    {
        return orderMapper.selectOrderList(order);
    }

    @Override
    public MesProductionOrder selectOrderById(Long id)
    {
        return orderMapper.selectOrderById(id);
    }

    @Override
    public boolean checkOrderCodeUnique(MesProductionOrder order)
    {
        Long id = StringUtils.isNull(order.getId()) ? -1L : order.getId();
        MesProductionOrder info = orderMapper.checkOrderCodeUnique(order.getOrderCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    @Transactional
    public int createOrder(MesProductionOrder order)
    {
        validateAndFillOrder(order);

        // 自动生成编码
        order.setOrderCode(MesCodeGenerator.generate("PO"));

        // 初始状态
        order.setStatus("DRAFT");
        order.setCompletedQty(BigDecimal.ZERO);

        return orderMapper.insertOrder(order);
    }

    @Override
    public int updateOrder(MesProductionOrder order)
    {
        MesProductionOrder existing = orderMapper.selectOrderById(order.getId());
        if (existing == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"DRAFT".equals(existing.getStatus()))
        {
            throw new ServiceException("只有草稿状态的订单才能修改");
        }
        if (order.getMaterialId() == null)
        {
            order.setMaterialId(existing.getMaterialId());
        }
        if (order.getPlannedQty() == null)
        {
            order.setPlannedQty(existing.getPlannedQty());
        }
        if (order.getPlannedStart() == null)
        {
            order.setPlannedStart(existing.getPlannedStart());
        }
        if (order.getPlannedEnd() == null)
        {
            order.setPlannedEnd(existing.getPlannedEnd());
        }
        validateAndFillOrder(order);
        return orderMapper.updateOrder(order);
    }

    private void validateAndFillOrder(MesProductionOrder order)
    {
        if (order.getPlannedQty() == null || order.getPlannedQty().compareTo(BigDecimal.ZERO) <= 0)
        {
            throw new ServiceException("计划数量必须大于0");
        }
        if (order.getPlannedStart() != null && order.getPlannedEnd() != null
            && order.getPlannedStart().after(order.getPlannedEnd()))
        {
            throw new ServiceException("计划结束日期不能早于开始日期");
        }
        if (order.getMaterialId() == null)
        {
            throw new ServiceException("物料不能为空");
        }
        MesMaterial material = materialMapper.selectMaterialById(order.getMaterialId());
        if (material == null)
        {
            throw new ServiceException("物料不存在");
        }
        order.setMaterialCode(material.getMaterialCode());
        order.setMaterialName(material.getMaterialName());
    }

    @Override
    public int deleteOrderByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            MesProductionOrder order = orderMapper.selectOrderById(id);
            if (order == null)
            {
                throw new ServiceException("订单不存在");
            }
            if (!"DRAFT".equals(order.getStatus()))
            {
                throw new ServiceException(String.format("订单【%s】不是草稿状态，不允许删除", order.getOrderCode()));
            }
        }
        return orderMapper.deleteOrderByIds(ids);
    }

    @Override
    @Transactional
    public int releaseOrder(Long id)
    {
        MesProductionOrder existing = orderMapper.selectOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"DRAFT".equals(existing.getStatus()))
        {
            throw new ServiceException("只有草稿状态的订单才能下发");
        }

        MesProductionOrder update = new MesProductionOrder();
        update.setId(id);
        update.setStatus("RELEASED");
        return orderMapper.updateOrder(update);
    }

    @Override
    @Transactional
    public int closeOrder(Long id)
    {
        MesProductionOrder existing = orderMapper.selectOrderById(id);
        if (existing == null)
        {
            throw new ServiceException("订单不存在");
        }
        if ("CLOSED".equals(existing.getStatus()))
        {
            throw new ServiceException("订单已关闭");
        }
        if ("DRAFT".equals(existing.getStatus()))
        {
            throw new ServiceException("草稿状态的订单不能关闭，请直接删除");
        }

        // 级联关闭未完成的工单
        workOrderMapper.closeWorkOrdersByOrderId(id);

        MesProductionOrder update = new MesProductionOrder();
        update.setId(id);
        update.setStatus("CLOSED");
        return orderMapper.updateOrder(update);
    }
}
