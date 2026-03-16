package com.ruoyi.report.domain;

import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 日产量报表查询参数DTO
 */
public class DailyReportDTO extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 开始日期 */
    private String startDate;

    /** 结束日期 */
    private String endDate;

    /** 产线ID */
    private Long lineId;

    /** 物料ID */
    private Long materialId;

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
