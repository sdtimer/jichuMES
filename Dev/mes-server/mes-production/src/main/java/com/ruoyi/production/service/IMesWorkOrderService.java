package com.ruoyi.production.service;

import java.util.List;
import com.ruoyi.production.domain.MesWorkOrder;

/**
 * 工单 服务层
 * 
 * @author liansu
 */
public interface IMesWorkOrderService
{
    /**
     * 查询工单列表
     */
    public List<MesWorkOrder> selectWorkOrderList(MesWorkOrder workOrder);

    /**
     * 通过工单ID查询工单
     */
    public MesWorkOrder selectWorkOrderById(Long id);

    /**
     * 根据订单ID查询工单列表
     */
    public List<MesWorkOrder> selectByOrderId(Long orderId);

    /**
     * 创建工单（关联订单，校验订单状态和数量）
     */
    public int createWorkOrder(MesWorkOrder workOrder);

    /**
     * 修改工单（仅CREATED状态可修改）
     */
    public int updateWorkOrder(MesWorkOrder workOrder);

    /**
     * 删除工单（仅CREATED状态可删除）
     */
    public int deleteWorkOrderByIds(Long[] ids);

    /**
     * 派工 CREATED → DISPATCHED
     */
    public int dispatchWorkOrder(MesWorkOrder workOrder);

    /**
     * 撤回派工 DISPATCHED → CREATED
     */
    public int recallDispatch(Long id);

    /**
     * 开始生产 DISPATCHED → IN_PROGRESS
     */
    public int startProduction(Long id);

    /**
     * 暂停生产 IN_PROGRESS → PAUSED
     */
    public int pauseProduction(Long id);

    /**
     * 恢复生产 PAUSED → IN_PROGRESS
     */
    public int resumeProduction(Long id);

    /**
     * 完工 IN_PROGRESS/PAUSED → COMPLETED
     */
    public int completeWorkOrder(Long id);

    /**
     * 关闭工单 COMPLETED → CLOSED
     */
    public int closeWorkOrder(Long id);
}
