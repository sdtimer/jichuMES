package com.ruoyi.basedata.domain;

import java.math.BigDecimal;
import java.util.Date;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 物料信息表 mes_material
 * 
 * @author liansu
 */
public class MesMaterial extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 物料ID */
    private Long id;

    /** 物料编码 */
    @Excel(name = "物料编码")
    private String materialCode;

    /** 物料名称 */
    @Excel(name = "物料名称")
    private String materialName;

    /** 物料类型 */
    @Excel(name = "物料类型")
    private String materialType;

    /** 物料大类编码 */
    @Excel(name = "物料大类编码")
    private String materialBroadCode;

    /** 物料大类 */
    @Excel(name = "物料大类")
    private String materialBroad;

    /** 物料分类 */
    @Excel(name = "物料分类")
    private String category;

    /** 产品系列 */
    @Excel(name = "产品系列")
    private String productSeries;

    /** 规格型号 */
    @Excel(name = "规格型号")
    private String spec;

    /** 计量单位(m/kg/pcs) */
    @Excel(name = "计量单位")
    private String unit;

    /** 米重上限(kg/m) */
    @Excel(name = "米重上限")
    private BigDecimal upperLimit;

    /** 米重下限(kg/m) */
    @Excel(name = "米重下限")
    private BigDecimal lowerLimit;

    /** 标准米重(kg/m) */
    @Excel(name = "标准米重")
    private BigDecimal standardMeterWeight;

    /** 包装重量(kg) */
    @Excel(name = "包装重量(kg)")
    private BigDecimal packingWeight;

    /** 状态（0停用 1正常） */
    @Excel(name = "状态", readConverterExp = "0=停用,1=正常")
    private Integer status;

    /** 排序 */
    private Integer sortOrder;

    /** ERP同步时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date erpSyncTime;

    /** ERP物料编码 */
    @Excel(name = "ERP物料编码")
    private String erpCode;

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

    @NotBlank(message = "物料编码不能为空")
    @Size(min = 0, max = 64, message = "物料编码长度不能超过64个字符")
    public String getMaterialCode()
    {
        return materialCode;
    }

    public void setMaterialCode(String materialCode)
    {
        this.materialCode = materialCode;
    }

    @NotBlank(message = "物料名称不能为空")
    @Size(min = 0, max = 256, message = "物料名称长度不能超过256个字符")
    public String getMaterialName()
    {
        return materialName;
    }

    public void setMaterialName(String materialName)
    {
        this.materialName = materialName;
    }

    public String getMaterialType()
    {
        return materialType;
    }

    public void setMaterialType(String materialType)
    {
        this.materialType = materialType;
    }

    public String getMaterialBroadCode()
    {
        return materialBroadCode;
    }

    public void setMaterialBroadCode(String materialBroadCode)
    {
        this.materialBroadCode = materialBroadCode;
    }

    public String getMaterialBroad()
    {
        return materialBroad;
    }

    public void setMaterialBroad(String materialBroad)
    {
        this.materialBroad = materialBroad;
    }

    public String getCategory()
    {
        return category;
    }

    public void setCategory(String category)
    {
        this.category = category;
    }

    public String getProductSeries()
    {
        return productSeries;
    }

    public void setProductSeries(String productSeries)
    {
        this.productSeries = productSeries;
    }

    public String getSpec()
    {
        return spec;
    }

    public void setSpec(String spec)
    {
        this.spec = spec;
    }

    public String getUnit()
    {
        return unit;
    }

    public void setUnit(String unit)
    {
        this.unit = unit;
    }

    public BigDecimal getUpperLimit()
    {
        return upperLimit;
    }

    public void setUpperLimit(BigDecimal upperLimit)
    {
        this.upperLimit = upperLimit;
    }

    public BigDecimal getLowerLimit()
    {
        return lowerLimit;
    }

    public void setLowerLimit(BigDecimal lowerLimit)
    {
        this.lowerLimit = lowerLimit;
    }

    public BigDecimal getStandardMeterWeight()
    {
        return standardMeterWeight;
    }

    public void setStandardMeterWeight(BigDecimal standardMeterWeight)
    {
        this.standardMeterWeight = standardMeterWeight;
    }

    public BigDecimal getPackingWeight()
    {
        return packingWeight;
    }

    public void setPackingWeight(BigDecimal packingWeight)
    {
        this.packingWeight = packingWeight;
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

    public Date getErpSyncTime()
    {
        return erpSyncTime;
    }

    public void setErpSyncTime(Date erpSyncTime)
    {
        this.erpSyncTime = erpSyncTime;
    }

    public String getErpCode()
    {
        return erpCode;
    }

    public void setErpCode(String erpCode)
    {
        this.erpCode = erpCode;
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
            .append("materialCode", getMaterialCode())
            .append("materialName", getMaterialName())
            .append("materialType", getMaterialType())
            .append("materialBroadCode", getMaterialBroadCode())
            .append("materialBroad", getMaterialBroad())
            .append("category", getCategory())
            .append("productSeries", getProductSeries())
            .append("spec", getSpec())
            .append("unit", getUnit())
            .append("upperLimit", getUpperLimit())
            .append("lowerLimit", getLowerLimit())
            .append("standardMeterWeight", getStandardMeterWeight())
            .append("packingWeight", getPackingWeight())
            .append("status", getStatus())
            .append("sortOrder", getSortOrder())
            .append("erpSyncTime", getErpSyncTime())
            .append("erpCode", getErpCode())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
