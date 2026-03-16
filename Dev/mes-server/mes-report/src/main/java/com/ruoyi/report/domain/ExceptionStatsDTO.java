package com.ruoyi.report.domain;

import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 异常统计查询参数DTO
 */
public class ExceptionStatsDTO extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 开始日期 */
    private String startDate;

    /** 结束日期 */
    private String endDate;

    /** 异常类型 */
    private String exceptionType;

    /** 异常级别 */
    private String exceptionLevel;

    /** 产线ID */
    private Long lineId;

    public String getStartDate() {
        return startDate;
    }

    public void setStartDate(String startDate) {
        this.startDate = startDate;
    }

    public String getEndDate() {
        return endDate;
    }

    public void setEndDate(String endDate) {
        this.endDate = endDate;
    }

    public String getExceptionType() {
        return exceptionType;
    }

    public void setExceptionType(String exceptionType) {
        this.exceptionType = exceptionType;
    }

    public String getExceptionLevel() {
        return exceptionLevel;
    }

    public void setExceptionLevel(String exceptionLevel) {
        this.exceptionLevel = exceptionLevel;
    }

    public Long getLineId() {
        return lineId;
    }

    public void setLineId(Long lineId) {
        this.lineId = lineId;
    }
}
