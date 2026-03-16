package com.ruoyi.report.domain;

import com.ruoyi.common.annotation.Excel;
import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 月产量报表视图对象VO
 */
public class MonthlyReportVO implements Serializable {

    private static final long serialVersionUID = 1L;

    @Excel(name = "月份")
    private String yearMonth;

    @Excel(name = "产线")
    private String lineName;

    @Excel(name = "物料")
    private String materialName;

    @Excel(name = "总数量")
    private Integer totalQty;

    @Excel(name = "总长度(m)")
    private BigDecimal totalLength;

    @Excel(name = "总重量(kg)")
    private BigDecimal totalWeight;

    @Excel(name = "合格总数")
    private Integer totalQualified;

    @Excel(name = "不合格总数")
    private Integer totalDefective;

    @Excel(name = "合格率(%)")
    private BigDecimal qualifiedRate;

    @Excel(name = "工单数")
    private Integer workOrderCount;

    // Getters and Setters
    public String getYearMonth() {
        return yearMonth;
    }

    public void setYearMonth(String yearMonth) {
        this.yearMonth = yearMonth;
    }

    public String getLineName() {
        return lineName;
    }

    public void setLineName(String lineName) {
        this.lineName = lineName;
    }

    public String getMaterialName() {
        return materialName;
    }

    public void setMaterialName(String materialName) {
        this.materialName = materialName;
    }

    public Integer getTotalQty() {
        return totalQty;
    }

    public void setTotalQty(Integer totalQty) {
        this.totalQty = totalQty;
    }

    public BigDecimal getTotalLength() {
        return totalLength;
    }

    public void setTotalLength(BigDecimal totalLength) {
        this.totalLength = totalLength;
    }

    public BigDecimal getTotalWeight() {
        return totalWeight;
    }

    public void setTotalWeight(BigDecimal totalWeight) {
        this.totalWeight = totalWeight;
    }

    public Integer getTotalQualified() {
        return totalQualified;
    }

    public void setTotalQualified(Integer totalQualified) {
        this.totalQualified = totalQualified;
    }

    public Integer getTotalDefective() {
        return totalDefective;
    }

    public void setTotalDefective(Integer totalDefective) {
        this.totalDefective = totalDefective;
    }

    public BigDecimal getQualifiedRate() {
        return qualifiedRate;
    }

    public void setQualifiedRate(BigDecimal qualifiedRate) {
        this.qualifiedRate = qualifiedRate;
    }

    public Integer getWorkOrderCount() {
        return workOrderCount;
    }

    public void setWorkOrderCount(Integer workOrderCount) {
        this.workOrderCount = workOrderCount;
    }
}
