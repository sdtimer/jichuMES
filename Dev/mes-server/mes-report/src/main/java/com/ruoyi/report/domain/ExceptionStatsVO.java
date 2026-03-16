package com.ruoyi.report.domain;

import com.ruoyi.common.annotation.Excel;
import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 异常统计视图对象VO
 */
public class ExceptionStatsVO implements Serializable {

    private static final long serialVersionUID = 1L;

    @Excel(name = "异常类型")
    private String exceptionType;

    @Excel(name = "异常级别")
    private String exceptionLevel;

    @Excel(name = "数量")
    private Integer count;

    @Excel(name = "平均处理时长(分钟)")
    private BigDecimal avgHandleTime;

    @Excel(name = "最短处理时长(分钟)")
    private BigDecimal minHandleTime;

    @Excel(name = "最长处理时长(分钟)")
    private BigDecimal maxHandleTime;

    // Getters and Setters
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

    public Integer getCount() {
        return count;
    }

    public void setCount(Integer count) {
        this.count = count;
    }

    public BigDecimal getAvgHandleTime() {
        return avgHandleTime;
    }

    public void setAvgHandleTime(BigDecimal avgHandleTime) {
        this.avgHandleTime = avgHandleTime;
    }

    public BigDecimal getMinHandleTime() {
        return minHandleTime;
    }

    public void setMinHandleTime(BigDecimal minHandleTime) {
        this.minHandleTime = minHandleTime;
    }

    public BigDecimal getMaxHandleTime() {
        return maxHandleTime;
    }

    public void setMaxHandleTime(BigDecimal maxHandleTime) {
        this.maxHandleTime = maxHandleTime;
    }
}
