package com.ruoyi.production.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 报工记录表 mes_work_report
 * 
 * @author liansu
 */
public class MesWorkReport extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 报工ID */
    private Long id;

    /** 报工编码 */
    @Excel(name = "报工编码")
    private String reportCode;

    /** 工单ID */
    private Long woId;

    /** 工单编码 */
    @Excel(name = "工单编码")
    private String woCode;

    /** 生产线ID */
    private Long lineId;

    /** 班次ID */
    private Long shiftId;

    /** 操作员ID */
    private Long operatorId;

    /** 操作员名称 */
    @Excel(name = "操作员")
    private String operatorName;

    /** 报工类型(NORMAL/COMPLETE) */
    @Excel(name = "报工类型")
    private String reportType;

    /** 产出数量 */
    @Excel(name = "产出数量")
    private BigDecimal outputQty;

    /** 良品数量 */
    @Excel(name = "良品数量")
    private BigDecimal goodQty;

    /** 不良数量 */
    @Excel(name = "不良数量")
    private BigDecimal defectQty;

    /** 计量单位 */
    private String unit;

    /** 重量(千克) */
    @Excel(name = "重量(kg)")
    private BigDecimal weight;

    /** 长度(米) */
    @Excel(name = "长度(m)")
    private BigDecimal length;

    /** 数据来源(MANUAL/IOT/MIXED) */
    @Excel(name = "数据来源")
    private String dataSource;

    /** 报工时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "报工时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date reportTime;

    /** 本次开始时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date startTime;

    /** 本次结束时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date endTime;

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

    public String getReportCode()
    {
        return reportCode;
    }

    public void setReportCode(String reportCode)
    {
        this.reportCode = reportCode;
    }

    public Long getWoId()
    {
        return woId;
    }

    public void setWoId(Long woId)
    {
        this.woId = woId;
    }

    public String getWoCode()
    {
        return woCode;
    }

    public void setWoCode(String woCode)
    {
        this.woCode = woCode;
    }

    public Long getLineId()
    {
        return lineId;
    }

    public void setLineId(Long lineId)
    {
        this.lineId = lineId;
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

    public String getReportType()
    {
        return reportType;
    }

    public void setReportType(String reportType)
    {
        this.reportType = reportType;
    }

    public BigDecimal getOutputQty()
    {
        return outputQty;
    }

    public void setOutputQty(BigDecimal outputQty)
    {
        this.outputQty = outputQty;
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

    public BigDecimal getWeight()
    {
        return weight;
    }

    public void setWeight(BigDecimal weight)
    {
        this.weight = weight;
    }

    public BigDecimal getLength()
    {
        return length;
    }

    public void setLength(BigDecimal length)
    {
        this.length = length;
    }

    public String getDataSource()
    {
        return dataSource;
    }

    public void setDataSource(String dataSource)
    {
        this.dataSource = dataSource;
    }

    public Date getReportTime()
    {
        return reportTime;
    }

    public void setReportTime(Date reportTime)
    {
        this.reportTime = reportTime;
    }

    public Date getStartTime()
    {
        return startTime;
    }

    public void setStartTime(Date startTime)
    {
        this.startTime = startTime;
    }

    public Date getEndTime()
    {
        return endTime;
    }

    public void setEndTime(Date endTime)
    {
        this.endTime = endTime;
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
            .append("reportCode", getReportCode())
            .append("woId", getWoId())
            .append("woCode", getWoCode())
            .append("lineId", getLineId())
            .append("operatorName", getOperatorName())
            .append("reportType", getReportType())
            .append("outputQty", getOutputQty())
            .append("goodQty", getGoodQty())
            .append("defectQty", getDefectQty())
            .append("weight", getWeight())
            .append("length", getLength())
            .append("dataSource", getDataSource())
            .append("reportTime", getReportTime())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .toString();
    }
}
