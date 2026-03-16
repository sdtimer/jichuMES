package com.ruoyi.quality.domain;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 异常记录表 mes_exception
 * 
 * @author liansu
 */
public class MesException extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 异常ID */
    private Long id;

    /** 异常编码 */
    @Excel(name = "异常编码")
    private String exceptionCode;

    /** 异常标题 */
    @Excel(name = "异常标题")
    private String title;

    /** 异常类型 (QUALITY/EQUIPMENT/MATERIAL/SAFETY/OTHER) */
    @Excel(name = "异常类型")
    private String exceptionType;

    /** 严重程度 (LOW/MEDIUM/HIGH/CRITICAL) */
    @Excel(name = "严重程度")
    private String severity;

    /** 工单ID */
    private Long woId;

    /** 工单编码 */
    @Excel(name = "工单编码")
    private String woCode;

    /** 产线ID */
    private Long lineId;

    /** 产线名称 */
    @Excel(name = "产线名称")
    private String lineName;

    /** 质检ID（关联质检记录） */
    private Long checkId;

    /** 上报人ID */
    private Long reporterId;

    /** 上报人名称 */
    @Excel(name = "上报人")
    private String reporterName;

    /** 上报时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "上报时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date reportTime;

    /** 处理人ID */
    private Long assigneeId;

    /** 处理人名称 */
    @Excel(name = "处理人")
    private String assigneeName;

    /** 分配时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date assignTime;

    /** 处理结果 */
    @Excel(name = "处理结果")
    private String handleResult;

    /** 处理时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date handleTime;

    /** 关闭时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date closeTime;

    /** 关闭人 */
    private String closeBy;

    /** 描述 */
    @Excel(name = "描述")
    private String description;

    /** 附件路径 */
    private String attachment;

    /** 异常状态 (REPORTED/ASSIGNED/HANDLING/CLOSED) */
    @Excel(name = "状态")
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

    public String getExceptionCode()
    {
        return exceptionCode;
    }

    public void setExceptionCode(String exceptionCode)
    {
        this.exceptionCode = exceptionCode;
    }

    public String getTitle()
    {
        return title;
    }

    public void setTitle(String title)
    {
        this.title = title;
    }

    public String getExceptionType()
    {
        return exceptionType;
    }

    public void setExceptionType(String exceptionType)
    {
        this.exceptionType = exceptionType;
    }

    public String getSeverity()
    {
        return severity;
    }

    public void setSeverity(String severity)
    {
        this.severity = severity;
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

    public String getLineName()
    {
        return lineName;
    }

    public void setLineName(String lineName)
    {
        this.lineName = lineName;
    }

    public Long getCheckId()
    {
        return checkId;
    }

    public void setCheckId(Long checkId)
    {
        this.checkId = checkId;
    }

    public Long getReporterId()
    {
        return reporterId;
    }

    public void setReporterId(Long reporterId)
    {
        this.reporterId = reporterId;
    }

    public String getReporterName()
    {
        return reporterName;
    }

    public void setReporterName(String reporterName)
    {
        this.reporterName = reporterName;
    }

    public Date getReportTime()
    {
        return reportTime;
    }

    public void setReportTime(Date reportTime)
    {
        this.reportTime = reportTime;
    }

    public Long getAssigneeId()
    {
        return assigneeId;
    }

    public void setAssigneeId(Long assigneeId)
    {
        this.assigneeId = assigneeId;
    }

    public String getAssigneeName()
    {
        return assigneeName;
    }

    public void setAssigneeName(String assigneeName)
    {
        this.assigneeName = assigneeName;
    }

    public Date getAssignTime()
    {
        return assignTime;
    }

    public void setAssignTime(Date assignTime)
    {
        this.assignTime = assignTime;
    }

    public String getHandleResult()
    {
        return handleResult;
    }

    public void setHandleResult(String handleResult)
    {
        this.handleResult = handleResult;
    }

    public Date getHandleTime()
    {
        return handleTime;
    }

    public void setHandleTime(Date handleTime)
    {
        this.handleTime = handleTime;
    }

    public Date getCloseTime()
    {
        return closeTime;
    }

    public void setCloseTime(Date closeTime)
    {
        this.closeTime = closeTime;
    }

    public String getCloseBy()
    {
        return closeBy;
    }

    public void setCloseBy(String closeBy)
    {
        this.closeBy = closeBy;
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
    public String toString()
    {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("id", getId())
            .append("exceptionCode", getExceptionCode())
            .append("title", getTitle())
            .append("exceptionType", getExceptionType())
            .append("severity", getSeverity())
            .append("status", getStatus())
            .append("reporterName", getReporterName())
            .append("reportTime", getReportTime())
            .append("createTime", getCreateTime())
            .toString();
    }
}
