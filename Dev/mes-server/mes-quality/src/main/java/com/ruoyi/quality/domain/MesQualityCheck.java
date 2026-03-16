package com.ruoyi.quality.domain;

import java.util.Date;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 质检记录表 mes_quality_check
 * 
 * @author liansu
 */
public class MesQualityCheck extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 质检ID */
    private Long id;

    /** 质检编码 */
    @Excel(name = "质检编码")
    private String checkCode;

    /** 工单ID */
    private Long woId;

    /** 工单编码 */
    @Excel(name = "工单编码")
    private String woCode;

    /** 物料ID */
    private Long materialId;

    /** 物料编码 */
    @Excel(name = "物料编码")
    private String materialCode;

    /** 物料名称 */
    @Excel(name = "物料名称")
    private String materialName;

    /** 产线ID */
    private Long lineId;

    /** 产线名称 */
    @Excel(name = "产线名称")
    private String lineName;

    /** 检验类型 (FIRST/PATROL/FINAL) */
    @Excel(name = "检验类型")
    private String checkType;

    /** 检验结果 (PASS/FAIL) */
    @Excel(name = "检验结果")
    private String result;

    /** 检验员ID */
    private Long inspectorId;

    /** 检验员名称 */
    @Excel(name = "检验员")
    private String inspectorName;

    /** 检验时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "检验时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date checkTime;

    /** 抽样数量 */
    @Excel(name = "抽样数量")
    private Integer sampleQty;

    /** 合格数量 */
    @Excel(name = "合格数量")
    private Integer passQty;

    /** 不合格数量 */
    @Excel(name = "不合格数量")
    private Integer failQty;

    /** 描述 */
    @Excel(name = "描述")
    private String description;

    /** 附件路径 */
    private String attachment;

    /** 删除标记 */
    private Integer delFlag;

    /** 质检明细列表（非数据库字段） */
    private List<MesQualityCheckDetail> details;

    public Long getId()
    {
        return id;
    }

    public void setId(Long id)
    {
        this.id = id;
    }

    public String getCheckCode()
    {
        return checkCode;
    }

    public void setCheckCode(String checkCode)
    {
        this.checkCode = checkCode;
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

    public String getCheckType()
    {
        return checkType;
    }

    public void setCheckType(String checkType)
    {
        this.checkType = checkType;
    }

    public String getResult()
    {
        return result;
    }

    public void setResult(String result)
    {
        this.result = result;
    }

    public Long getInspectorId()
    {
        return inspectorId;
    }

    public void setInspectorId(Long inspectorId)
    {
        this.inspectorId = inspectorId;
    }

    public String getInspectorName()
    {
        return inspectorName;
    }

    public void setInspectorName(String inspectorName)
    {
        this.inspectorName = inspectorName;
    }

    public Date getCheckTime()
    {
        return checkTime;
    }

    public void setCheckTime(Date checkTime)
    {
        this.checkTime = checkTime;
    }

    public Integer getSampleQty()
    {
        return sampleQty;
    }

    public void setSampleQty(Integer sampleQty)
    {
        this.sampleQty = sampleQty;
    }

    public Integer getPassQty()
    {
        return passQty;
    }

    public void setPassQty(Integer passQty)
    {
        this.passQty = passQty;
    }

    public Integer getFailQty()
    {
        return failQty;
    }

    public void setFailQty(Integer failQty)
    {
        this.failQty = failQty;
    }

    public String getDescription()
    {
        return description;
    }

    public void setDescription(String description)
    {
        this.description = description;
    }

    public String getAttachment()
    {
        return attachment;
    }

    public void setAttachment(String attachment)
    {
        this.attachment = attachment;
    }

    public Integer getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(Integer delFlag)
    {
        this.delFlag = delFlag;
    }

    public List<MesQualityCheckDetail> getDetails()
    {
        return details;
    }

    public void setDetails(List<MesQualityCheckDetail> details)
    {
        this.details = details;
    }

    @Override
    public String toString()
    {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("id", getId())
            .append("checkCode", getCheckCode())
            .append("woId", getWoId())
            .append("woCode", getWoCode())
            .append("checkType", getCheckType())
            .append("result", getResult())
            .append("inspectorName", getInspectorName())
            .append("checkTime", getCheckTime())
            .append("createTime", getCreateTime())
            .toString();
    }
}
