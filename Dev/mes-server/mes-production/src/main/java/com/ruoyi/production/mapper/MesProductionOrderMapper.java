package com.ruoyi.production.mapper;

import java.util.List;
import com.ruoyi.production.domain.MesProductionOrder;

/**
 * 生产订单 数据层
 * 
 * @author liansu
 */
public interface MesProductionOrderMapper
{
    /**
     * 查询生产订单列表
     * 
     * @param order 生产订单信息
     * @return 生产订单集合
     */
    public List<MesProductionOrder> selectOrderList(MesProductionOrder order);

    /**
     * 通过订单ID查询生产订单
     * 
     * @param id 订单ID
     * @return 生产订单信息
     */
    public MesProductionOrder selectOrderById(Long id);

    /**
     * 校验订单编码是否唯一
     * 
     * @param orderCode 订单编码
     * @return 生产订单信息
     */
    public MesProductionOrder checkOrderCodeUnique(String orderCode);

    /**
     * 新增生产订单
     * 
     * @param order 生产订单信息
     * @return 结果
     */
    public int insertOrder(MesProductionOrder order);

    /**
     * 修改生产订单
     * 
     * @param order 生产订单信息
     * @return 结果
     */
    public int updateOrder(MesProductionOrder order);

    /**
     * 批量删除生产订单
     * 
     * @param ids 需要删除的订单ID
     * @return 结果
     */
    public int deleteOrderByIds(Long[] ids);
}
