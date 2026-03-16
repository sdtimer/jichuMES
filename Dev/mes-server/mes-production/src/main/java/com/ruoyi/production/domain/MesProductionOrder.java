package com.ruoyi.production.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 生产订单表 mes_production_order
 * 
 * @author liansu
 */
public class MesProductionOrder extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 订单ID */
    private Long id;

    /** 订单编码 */
    @Excel(name = "订单编码")
    private String orderCode;

    /** 订单名称 */
    @Excel(name = "订单名称")
    private String orderName;

    /** 客户名称 */
    @Excel(name = "客户名称")
    private String customerName;

    /** 客户编码 */
    @Excel(name = "客户编码")
    private String customerCode;

    /** 物料ID */
    private Long materialId;

    /** 物料编码 */
    @Excel(name = "物料编码")
    private String materialCode;

    /** 物料名称 */
    @Excel(name = "物料名称")
    private String materialName;

    /** 计划数量 */
    @Excel(name = "计划数量")
    private BigDecimal plannedQty;

    /** 完成数量 */
    @Excel(name = "完成数量")
    private BigDecimal completedQty;

    /** 计量单位 */
    @Excel(name = "计量单位")
    private String unit;

    /** 计划开始日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "计划开始日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date plannedStart;

    /** 计划结束日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "计划结束日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date plannedEnd;

    /** 实际开始时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date actualStart;

    /** 实际结束时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date actualEnd;

    /** 优先级（0普通 1高 2紧急） */
    @Excel(name = "优先级", readConverterExp = "0=普通,1=高,2=紧急")
    private Integer priority;

    /** 订单状态 (DRAFT/RELEASED/IN_PROGRESS/COMPLETED/CLOSED) */
    @Excel(name = "订单状态")
    private String status;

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

    public String getOrderCode()
    {
        return orderCode;
    }

    public void setOrderCode(String orderCode)
    {
        this.orderCode = orderCode;
    }

    public String getOrderName()
    {
        return orderName;
    }

    public void setOrderName(String orderName)
    {
        this.orderName = orderName;
    }

    public String getCustomerName()
    {
        return customerName;
    }

    public void setCustomerName(String customerName)
    {
        this.customerName = customerName;
    }

    public String getCustomerCode()
    {
        return customerCode;
    }

    public void setCustomerCode(String customerCode)
    {
        this.customerCode = customerCode;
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

    public String getUnit()
    {
        return unit;
    }

    public void setUnit(String unit)
    {
        this.unit = unit;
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

    public Integer getPriority()
    {
        return priority;
    }

    public void setPriority(Integer priority)
    {
        this.priority = priority;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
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
            .append("orderCode", getOrderCode())
            .append("orderName", getOrderName())
            .append("customerName", getCustomerName())
            .append("materialId", getMaterialId())
            .append("materialCode", getMaterialCode())
            .append("materialName", getMaterialName())
            .append("plannedQty", getPlannedQty())
            .append("completedQty", getCompletedQty())
            .append("unit", getUnit())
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
