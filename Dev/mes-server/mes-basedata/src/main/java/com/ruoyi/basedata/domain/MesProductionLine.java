package com.ruoyi.basedata.domain;

import java.math.BigDecimal;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import javax.validation.constraints.Size;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 生产线信息表 mes_production_line
 * 
 * @author liansu
 */
public class MesProductionLine extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 生产线ID */
    private Long id;

    /** 生产线编码 */
    @Excel(name = "生产线编码")
    private String lineCode;

    /** 生产线名称 */
    @Excel(name = "生产线名称")
    private String lineName;

    /** 所属车间ID */
    private Long workshopId;

    /** 所属车间名称（非数据库字段） */
    @Excel(name = "所属车间")
    private String workshopName;

    /** 生产线类型(PIPE/PROFILE/SHEET) */
    @Excel(name = "生产线类型")
    private String lineType;

    /** 额定产能(米/小时) */
    @Excel(name = "额定产能(m/h)")
    private BigDecimal capacity;

    /** IOT设备标识 */
    @Excel(name = "IOT设备标识")
    private String iotDeviceId;

    /** IOT启用(0=否,1=是) */
    @Excel(name = "IOT启用", readConverterExp = "0=否,1=是")
    private Integer iotEnable;

    /** 状态（0停用 1正常） */
    @Excel(name = "状态", readConverterExp = "0=停用,1=正常")
    private Integer status;

    /** 排序 */
    private Integer sortOrder;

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

    @NotBlank(message = "生产线编码不能为空")
    @Size(min = 0, max = 64, message = "生产线编码长度不能超过64个字符")
    public String getLineCode()
    {
        return lineCode;
    }

    public void setLineCode(String lineCode)
    {
        this.lineCode = lineCode;
    }

    @NotBlank(message = "生产线名称不能为空")
    @Size(min = 0, max = 128, message = "生产线名称长度不能超过128个字符")
    public String getLineName()
    {
        return lineName;
    }

    public void setLineName(String lineName)
    {
        this.lineName = lineName;
    }

    @NotNull(message = "所属车间不能为空")
    public Long getWorkshopId()
    {
        return workshopId;
    }

    public void setWorkshopId(Long workshopId)
    {
        this.workshopId = workshopId;
    }

    public String getWorkshopName()
    {
        return workshopName;
    }

    public void setWorkshopName(String workshopName)
    {
        this.workshopName = workshopName;
    }

    public String getLineType()
    {
        return lineType;
    }

    public void setLineType(String lineType)
    {
        this.lineType = lineType;
    }

    public BigDecimal getCapacity()
    {
        return capacity;
    }

    public void setCapacity(BigDecimal capacity)
    {
        this.capacity = capacity;
    }

    public String getIotDeviceId()
    {
        return iotDeviceId;
    }

    public void setIotDeviceId(String iotDeviceId)
    {
        this.iotDeviceId = iotDeviceId;
    }

    public Integer getIotEnable()
    {
        return iotEnable;
    }

    public void setIotEnable(Integer iotEnable)
    {
        this.iotEnable = iotEnable;
    }

    public Integer getStatus()
    {
        return status;
    }

    public void setStatus(Integer status)
    {
        this.status = status;
    }

    public Integer getSortOrder()
    {
        return sortOrder;
    }

    public void setSortOrder(Integer sortOrder)
    {
        this.sortOrder = sortOrder;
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
            .append("lineCode", getLineCode())
            .append("lineName", getLineName())
            .append("workshopId", getWorkshopId())
            .append("lineType", getLineType())
            .append("capacity", getCapacity())
            .append("iotDeviceId", getIotDeviceId())
            .append("iotEnable", getIotEnable())
            .append("status", getStatus())
            .append("sortOrder", getSortOrder())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
