package com.ruoyi.report.domain;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * 生产看板视图对象
 * 展示产线实时生产数据
 */
public class DashboardVO implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 产线ID */
    private Long lineId;

    /** 产线名称 */
    private String lineName;

    /** 产线状态 */
    private String lineStatus;

    /** 当前工单编号 */
    private String workOrderCode;

    /** 工单状态 */
    private String workOrderStatus;

    /** 物料名称 */
    private String materialName;

    /** 计划数量 */
    private Integer plannedQty;

    /** 已完成数量 */
    private Integer completedQty;

    /** 完成百分比 */
    private BigDecimal completionRate;

    /** 今日产量 */
    private Integer todayQty;

    /** 今日产量(米) */
    private BigDecimal todayLength;

    /** 今日产量(公斤) */
    private BigDecimal todayWeight;

    /** 合格率 */
    private BigDecimal qualifiedRate;

    /** 在线设备数 */
    private Integer equipmentOnlineCount;

    /** 设备总数 */
    private Integer equipmentTotalCount;

    /** 待处理异常数 */
    private Integer pendingExceptionCount;

    public DashboardVO() {
        // 初始化默认值
        this.todayQty = 0;
        this.todayLength = BigDecimal.ZERO;
        this.todayWeight = BigDecimal.ZERO;
        this.equipmentOnlineCount = 0;
        this.equipmentTotalCount = 0;
        this.pendingExceptionCount = 0;
    }

    // Getters and Setters
    public Long getLineId() {
        return lineId;
    }

    public void setLineId(Long lineId) {
        this.lineId = lineId;
    }

    public String getLineName() {
        return lineName;
    }

    public void setLineName(String lineName) {
        this.lineName = lineName;
    }

    public String getLineStatus() {
        return lineStatus;
    }

    public void setLineStatus(String lineStatus) {
        this.lineStatus = lineStatus;
    }

    public String getWorkOrderCode() {
        return workOrderCode;
    }

    public void setWorkOrderCode(String workOrderCode) {
        this.workOrderCode = workOrderCode;
    }

    public String getWorkOrderStatus() {
        return workOrderStatus;
    }

    public void setWorkOrderStatus(String workOrderStatus) {
        this.workOrderStatus = workOrderStatus;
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

    public Integer getCompletedQty() {
        return completedQty;
    }

    public void setCompletedQty(Integer completedQty) {
        this.completedQty = completedQty;
    }

    public BigDecimal getCompletionRate() {
        return completionRate;
    }

    public void setCompletionRate(BigDecimal completionRate) {
        this.completionRate = completionRate;
    }

    public Integer getTodayQty() {
        return todayQty;
    }

    public void setTodayQty(Integer todayQty) {
        this.todayQty = todayQty;
    }

    public BigDecimal getTodayLength() {
        return todayLength;
    }

    public void setTodayLength(BigDecimal todayLength) {
        this.todayLength = todayLength;
    }

    public BigDecimal getTodayWeight() {
        return todayWeight;
    }

    public void setTodayWeight(BigDecimal todayWeight) {
        this.todayWeight = todayWeight;
    }

    public BigDecimal getQualifiedRate() {
        return qualifiedRate;
    }

    public void setQualifiedRate(BigDecimal qualifiedRate) {
        this.qualifiedRate = qualifiedRate;
    }

    public Integer getEquipmentOnlineCount() {
        return equipmentOnlineCount;
    }

    public void setEquipmentOnlineCount(Integer equipmentOnlineCount) {
        this.equipmentOnlineCount = equipmentOnlineCount;
    }

    public Integer getEquipmentTotalCount() {
        return equipmentTotalCount;
    }

    public void setEquipmentTotalCount(Integer equipmentTotalCount) {
        this.equipmentTotalCount = equipmentTotalCount;
    }

    public Integer getPendingExceptionCount() {
        return pendingExceptionCount;
    }

    public void setPendingExceptionCount(Integer pendingExceptionCount) {
        this.pendingExceptionCount = pendingExceptionCount;
    }
}
