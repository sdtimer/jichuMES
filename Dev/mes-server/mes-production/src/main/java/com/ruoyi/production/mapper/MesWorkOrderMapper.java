package com.ruoyi.production.mapper;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.production.domain.MesWorkOrder;

/**
 * 工单 数据层
 * 
 * @author liansu
 */
public interface MesWorkOrderMapper
{
    /**
     * 查询工单列表
     * 
     * @param workOrder 工单信息
     * @return 工单集合
     */
    public List<MesWorkOrder> selectWorkOrderList(MesWorkOrder workOrder);

    /**
     * 通过工单ID查询工单
     * 
     * @param id 工单ID
     * @return 工单信息
     */
    public MesWorkOrder selectWorkOrderById(Long id);

    /**
     * 根据订单ID查询工单列表
     * 
     * @param orderId 订单ID
     * @return 工单列表
     */
    public List<MesWorkOrder> selectByOrderId(Long orderId);

    /**
     * 统计订单下工单的计划数量总和
     * 
     * @param orderId 订单ID
     * @return 计划数量总和
     */
    public BigDecimal sumPlannedQtyByOrderId(Long orderId);

    /**
     * 统计指定产线和状态的工单数量
     * 
     * @param lineId 产线ID
     * @param status 工单状态
     * @return 工单数量
     */
    public int countByLineAndStatus(@Param("lineId") Long lineId, @Param("status") String status);

    /**
     * 校验工单编码是否唯一
     * 
     * @param woCode 工单编码
     * @return 工单信息
     */
    public MesWorkOrder checkWoCodeUnique(String woCode);

    /**
     * 新增工单
     * 
     * @param workOrder 工单信息
     * @return 结果
     */
    public int insertWorkOrder(MesWorkOrder workOrder);

    /**
     * 修改工单
     * 
     * @param workOrder 工单信息
     * @return 结果
     */
    public int updateWorkOrder(MesWorkOrder workOrder);

    /**
     * 原子更新工单报工累计，防止并发超报
     *
     * @param id 工单ID
     * @param outputQty 报工产出
     * @param goodQty 良品数
     * @param defectQty 不良数
     * @param weight 重量
     * @param length 长度
     * @return 结果
     */
    public int increaseProgressAtomically(@Param("id") Long id,
                                          @Param("outputQty") BigDecimal outputQty,
                                          @Param("goodQty") BigDecimal goodQty,
                                          @Param("defectQty") BigDecimal defectQty,
                                          @Param("weight") BigDecimal weight,
                                          @Param("length") BigDecimal length);

    /**
     * 工单开工原子检查并更新，避免同产线并发多单开工
     *
     * @param id 工单ID
     * @param lineId 产线ID
     * @param actualStart 开始时间
     * @return 结果
     */
    public int startIfLineAvailable(@Param("id") Long id, @Param("lineId") Long lineId, @Param("actualStart") Date actualStart);

    /**
     * 批量删除工单
     * 
     * @param ids 需要删除的工单ID
     * @return 结果
     */
    public int deleteWorkOrderByIds(Long[] ids);

    /**
     * 根据订单ID批量关闭未完成工单
     * 
     * @param orderId 订单ID
     * @return 结果
     */
    public int closeWorkOrdersByOrderId(Long orderId);
}
