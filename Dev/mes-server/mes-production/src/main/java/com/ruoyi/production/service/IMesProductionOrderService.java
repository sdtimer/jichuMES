package com.ruoyi.production.service;

import java.util.List;
import com.ruoyi.production.domain.MesProductionOrder;

/**
 * 生产订单 服务层
 * 
 * @author liansu
 */
public interface IMesProductionOrderService
{
    /**
     * 查询生产订单列表
     */
    public List<MesProductionOrder> selectOrderList(MesProductionOrder order);

    /**
     * 通过订单ID查询生产订单
     */
    public MesProductionOrder selectOrderById(Long id);

    /**
     * 校验订单编码是否唯一
     */
    public boolean checkOrderCodeUnique(MesProductionOrder order);

    /**
     * 创建生产订单（状态=DRAFT，自动生成编码）
     */
    public int createOrder(MesProductionOrder order);

    /**
     * 修改生产订单（仅DRAFT状态可修改）
     */
    public int updateOrder(MesProductionOrder order);

    /**
     * 删除生产订单（仅DRAFT状态可删除）
     */
    public int deleteOrderByIds(Long[] ids);

    /**
     * 下发订单 DRAFT → RELEASED
     */
    public int releaseOrder(Long id);

    /**
     * 关闭订单（级联关闭未完成工单）
     */
    public int closeOrder(Long id);
}
