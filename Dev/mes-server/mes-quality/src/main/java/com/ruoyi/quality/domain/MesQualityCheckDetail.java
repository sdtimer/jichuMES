package com.ruoyi.quality.domain;

import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 质检明细表 mes_quality_check_detail
 * 
 * @author liansu
 */
public class MesQualityCheckDetail extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 明细ID */
    private Long id;

    /** 质检ID */
    private Long checkId;

    /** 检验项名称 */
    @Excel(name = "检验项")
    private String itemName;

    /** 检验项结果 (PASS/FAIL) */
    @Excel(name = "检验结果")
    private String itemResult;

    /** 描述 */
    @Excel(name = "描述")
    private String description;

    /** 附件路径 */
    private String attachment;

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

    public Long getCheckId()
    {
        return checkId;
    }

    public void setCheckId(Long checkId)
    {
        this.checkId = checkId;
    }

    public String getItemName()
    {
        return itemName;
    }

    public void setItemName(String itemName)
    {
        this.itemName = itemName;
    }

    public String getItemResult()
    {
        return itemResult;
    }

    public void setItemResult(String itemResult)
    {
        this.itemResult = itemResult;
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

    @Override
    public String toString()
    {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("id", getId())
            .append("checkId", getCheckId())
            .append("itemName", getItemName())
            .append("itemResult", getItemResult())
            .append("description", getDescription())
            .toString();
    }
}
