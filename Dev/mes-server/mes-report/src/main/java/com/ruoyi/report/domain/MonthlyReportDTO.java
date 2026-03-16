package com.ruoyi.report.domain;

import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 月产量报表查询参数DTO
 */
public class MonthlyReportDTO extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 年月(格式:yyyy-MM) */
    private String yearMonth;

    /** 产线ID */
    private Long lineId;

    /** 物料ID */
    private Long materialId;

    public String getYearMonth() {
        return yearMonth;
    }

    public void setYearMonth(String yearMonth) {
        this.yearMonth = yearMonth;
    }

    public Long getLineId() {
        return lineId;
    }

    public void setLineId(Long lineId) {
        this.lineId = lineId;
    }

    public Long getMaterialId() {
        return materialId;
    }

    public void setMaterialId(Long materialId) {
        this.materialId = materialId;
    }
}
