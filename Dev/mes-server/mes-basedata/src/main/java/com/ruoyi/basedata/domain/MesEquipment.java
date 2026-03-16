package com.ruoyi.basedata.domain;

import java.util.Date;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 设备信息表 mes_equipment
 * 
 * @author liansu
 */
public class MesEquipment extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 设备ID */
    private Long id;

    /** 设备编码 */
    @Excel(name = "设备编码")
    private String equipCode;

    /** 设备名称 */
    @Excel(name = "设备名称")
    private String equipName;

    /** 设备类型 */
    @Excel(name = "设备类型")
    private String equipType;

    /** 所属产线ID */
    private Long lineId;

    /** 所属产线名称（非数据库字段） */
    @Excel(name = "所属产线")
    private String lineName;

    /** 所属车间ID */
    private Long workshopId;

    /** 所属车间名称（非数据库字段） */
    @Excel(name = "所属车间")
    private String workshopName;

    /** 品牌 */
    @Excel(name = "品牌")
    private String brand;

    /** 型号 */
    @Excel(name = "型号")
    private String model;

    /** 出厂编号 */
    @Excel(name = "出厂编号")
    private String serialNumber;

    /** 购入日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "购入日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date purchaseDate;

    /** 安装日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "安装日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date installDate;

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

    @NotBlank(message = "设备编码不能为空")
    @Size(min = 0, max = 64, message = "设备编码长度不能超过64个字符")
    public String getEquipCode()
    {
        return equipCode;
    }

    public void setEquipCode(String equipCode)
    {
        this.equipCode = equipCode;
    }

    @NotBlank(message = "设备名称不能为空")
    @Size(min = 0, max = 128, message = "设备名称长度不能超过128个字符")
    public String getEquipName()
    {
        return equipName;
    }

    public void setEquipName(String equipName)
    {
        this.equipName = equipName;
    }

    public String getEquipType()
    {
        return equipType;
    }

    public void setEquipType(String equipType)
    {
        this.equipType = equipType;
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

    public String getBrand()
    {
        return brand;
    }

    public void setBrand(String brand)
    {
        this.brand = brand;
    }

    public String getModel()
    {
        return model;
    }

    public void setModel(String model)
    {
        this.model = model;
    }

    public String getSerialNumber()
    {
        return serialNumber;
    }

    public void setSerialNumber(String serialNumber)
    {
        this.serialNumber = serialNumber;
    }

    public Date getPurchaseDate()
    {
        return purchaseDate;
    }

    public void setPurchaseDate(Date purchaseDate)
    {
        this.purchaseDate = purchaseDate;
    }

    public Date getInstallDate()
    {
        return installDate;
    }

    public void setInstallDate(Date installDate)
    {
        this.installDate = installDate;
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
            .append("equipCode", getEquipCode())
            .append("equipName", getEquipName())
            .append("equipType", getEquipType())
            .append("lineId", getLineId())
            .append("workshopId", getWorkshopId())
            .append("brand", getBrand())
            .append("model", getModel())
            .append("serialNumber", getSerialNumber())
            .append("purchaseDate", getPurchaseDate())
            .append("installDate", getInstallDate())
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
