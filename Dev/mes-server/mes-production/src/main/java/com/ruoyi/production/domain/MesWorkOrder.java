package com.ruoyi.production.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 工单表 mes_work_order（基础版）
 * 
 * @author liansu
 */
public class MesWorkOrder extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 工单ID */
    private Long id;

    /** 工单编码 */
    @Excel(name = "工单编码")
    private String woCode;

    /** 所属订单ID */
    private Long orderId;

    /** 所属订单编码 */
    @Excel(name = "订单编码")
    private String orderCode;

    /** 物料ID */
    private Long materialId;

    /** 物料编码 */
    @Excel(name = "物料编码")
    private String materialCode;

    /** 物料名称 */
    @Excel(name = "物料名称")
    private String materialName;

    /** 生产线ID */
    private Long lineId;

    /** 生产线名称 */
    @Excel(name = "生产线")
    private String lineName;

    /** 班次ID */
    private Long shiftId;

    /** 操作员ID */
    private Long operatorId;

    /** 操作员名称 */
    @Excel(name = "操作员")
    private String operatorName;

    /** 计划数量 */
    @Excel(name = "计划数量")
    private BigDecimal plannedQty;

    /** 完成数量 */
    @Excel(name = "完成数量")
    private BigDecimal completedQty;

    /** 良品数量 */
    private BigDecimal goodQty;

    /** 不良数量 */
    private BigDecimal defectQty;

    /** 计量单位 */
    private String unit;

    /** 总重量(千克) */
    private BigDecimal totalWeight;

    /** 总长度(米) */
    private BigDecimal totalLength;

    /** 计划开始时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date plannedStart;

    /** 计划结束时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date plannedEnd;

    /** 实际开始时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date actualStart;

    /** 实际结束时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date actualEnd;

    /** 工单状态 (CREATED/DISPATCHED/IN_PROGRESS/PAUSED/COMPLETED/CLOSED) */
    @Excel(name = "工单状态")
    private String status;

    /** 派工时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date dispatchTime;

    /** 派工人 */
    private String dispatchBy;

    /** 完工时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date completeTime;

    /** 优先级（0普通 1高 2紧急） */
    @Excel(name = "优先级", readConverterExp = "0=普通,1=高,2=紧急")
    private Integer priority;

    /** 删除标记 */
    private Integer delFlag;

    public Long getId()
    {
        return id;
    }

    public void setId(Long id)
    {
        this.id = id;
    }

    public String getWoCode()
    {
        return woCode;
    }

    public void setWoCode(String woCode)
    {
        this.woCode = woCode;
    }

    public Long getOrderId()
    {
        return orderId;
    }

    public void setOrderId(Long orderId)
    {
        this.orderId = orderId;
    }

    public String getOrderCode()
    {
        return orderCode;
    }

    public void setOrderCode(String orderCode)
    {
        this.orderCode = orderCode;
    }

    public Long getMaterialId()
    {
        return materialId;
    }

    public void setMaterialId(Long materialId)
    {
        this.materialId = materialId;
    }

    public String getMaterialCode()
    {
        return materialCode;
    }

    public void setMaterialCode(String materialCode)
    {
        this.materialCode = materialCode;
    }

    public String getMaterialName()
    {
        return materialName;
    }

    public void setMaterialName(String materialName)
    {
        this.materialName = materialName;
    }

    public Long getLineId()
    {
        return lineId;
    }

    public void setLineId(Long lineId)
    {
        this.lineId = lineId;
    }

    public String getLineName()
    {
        return lineName;
    }

    public void setLineName(String lineName)
    {
        this.lineName = lineName;
    }

    public Long getShiftId()
    {
        return shiftId;
    }

    public void setShiftId(Long shiftId)
    {
        this.shiftId = shiftId;
    }

    public Long getOperatorId()
    {
        return operatorId;
    }

    public void setOperatorId(Long operatorId)
    {
        this.operatorId = operatorId;
    }

    public String getOperatorName()
    {
        return operatorName;
    }

    public void setOperatorName(String operatorName)
    {
        this.operatorName = operatorName;
    }

    public BigDecimal getPlannedQty()
    {
        return plannedQty;
    }

    public void setPlannedQty(BigDecimal plannedQty)
    {
        this.plannedQty = plannedQty;
    }

    public BigDecimal getCompletedQty()
    {
        return completedQty;
    }

    public void setCompletedQty(BigDecimal completedQty)
    {
        this.completedQty = completedQty;
    }

    public BigDecimal getGoodQty()
    {
        return goodQty;
    }

    public void setGoodQty(BigDecimal goodQty)
    {
        this.goodQty = goodQty;
    }

    public BigDecimal getDefectQty()
    {
        return defectQty;
    }

    public void setDefectQty(BigDecimal defectQty)
    {
        this.defectQty = defectQty;
    }

    public String getUnit()
    {
        return unit;
    }

    public void setUnit(String unit)
    {
        this.unit = unit;
    }

    public BigDecimal getTotalWeight()
    {
        return totalWeight;
    }

    public void setTotalWeight(BigDecimal totalWeight)
    {
        this.totalWeight = totalWeight;
    }

    public BigDecimal getTotalLength()
    {
        return totalLength;
    }

    public void setTotalLength(BigDecimal totalLength)
    {
        this.totalLength = totalLength;
    }

    public Date getPlannedStart()
    {
        return plannedStart;
    }

    public void setPlannedStart(Date plannedStart)
    {
        this.plannedStart = plannedStart;
    }

    public Date getPlannedEnd()
    {
        return plannedEnd;
    }

    public void setPlannedEnd(Date plannedEnd)
    {
        this.plannedEnd = plannedEnd;
    }

    public Date getActualStart()
    {
        return actualStart;
    }

    public void setActualStart(Date actualStart)
    {
        this.actualStart = actualStart;
    }

    public Date getActualEnd()
    {
        return actualEnd;
    }

    public void setActualEnd(Date actualEnd)
    {
        this.actualEnd = actualEnd;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public Date getDispatchTime()
    {
        return dispatchTime;
    }

    public void setDispatchTime(Date dispatchTime)
    {
        this.dispatchTime = dispatchTime;
    }

    public String getDispatchBy()
    {
        return dispatchBy;
    }

    public void setDispatchBy(String dispatchBy)
    {
        this.dispatchBy = dispatchBy;
    }

    public Date getCompleteTime()
    {
        return completeTime;
    }

    public void setCompleteTime(Date completeTime)
    {
        this.completeTime = completeTime;
    }

    public Integer getPriority()
    {
        return priority;
    }

    public void setPriority(Integer priority)
    {
        this.priority = priority;
    }

    public Integer getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(Integer delFlag)
    {
        this.delFlag = delFlag;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("id", getId())
            .append("woCode", getWoCode())
            .append("orderId", getOrderId())
            .append("orderCode", getOrderCode())
            .append("materialId", getMaterialId())
            .append("materialName", getMaterialName())
            .append("lineId", getLineId())
            .append("lineName", getLineName())
            .append("operatorName", getOperatorName())
            .append("plannedQty", getPlannedQty())
            .append("completedQty", getCompletedQty())
            .append("status", getStatus())
            .append("priority", getPriority())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
