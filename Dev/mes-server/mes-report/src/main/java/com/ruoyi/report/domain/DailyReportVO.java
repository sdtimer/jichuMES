package com.ruoyi.report.domain;

import com.ruoyi.common.annotation.Excel;
import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 日产量报表视图对象VO
 */
public class DailyReportVO implements Serializable {

    private static final long serialVersionUID = 1L;

    @Excel(name = "日期")
    private String reportDate;

    @Excel(name = "产线")
    private String lineName;

    @Excel(name = "物料")
    private String materialName;

    @Excel(name = "计划数量")
    private Integer plannedQty;

    @Excel(name = "实际数量")
    private Integer actualQty;

    @Excel(name = "实际长度(m)")
    private BigDecimal actualLength;

    @Excel(name = "实际重量(kg)")
    private BigDecimal actualWeight;

    @Excel(name = "合格数量")
    private Integer qualifiedQty;

    @Excel(name = "不合格数量")
    private Integer defectiveQty;

    @Excel(name = "合格率(%)")
    private BigDecimal qualifiedRate;

    // Getters and Setters
    public String getReportDate() {
        return reportDate;
    }

    public void setReportDate(String reportDate) {
        this.reportDate = reportDate;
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

    public Integer getPlannedQty() {
        return plannedQty;
    }

    public void setPlannedQty(Integer plannedQty) {
        this.plannedQty = plannedQty;
    }

    public Integer getActualQty() {
        return actualQty;
    }

    public void setActualQty(Integer actualQty) {
        this.actualQty = actualQty;
    }

    public BigDecimal getActualLength() {
        return actualLength;
    }

    public void setActualLength(BigDecimal actualLength) {
        this.actualLength = actualLength;
    }

    public BigDecimal getActualWeight() {
        return actualWeight;
    }

    public void setActualWeight(BigDecimal actualWeight) {
        this.actualWeight = actualWeight;
    }

    public Integer getQualifiedQty() {
        return qualifiedQty;
    }

    public void setQualifiedQty(Integer qualifiedQty) {
        this.qualifiedQty = qualifiedQty;
    }

    public Integer getDefectiveQty() {
        return defectiveQty;
    }

    public void setDefectiveQty(Integer defectiveQty) {
        this.defectiveQty = defectiveQty;
    }

    public BigDecimal getQualifiedRate() {
        return qualifiedRate;
    }

    public void setQualifiedRate(BigDecimal qualifiedRate) {
        this.qualifiedRate = qualifiedRate;
    }
}
