package com.ruoyi.production.service;

import java.util.List;
import com.ruoyi.production.domain.MesWorkReport;

/**
 * 报工记录 服务层
 * 
 * @author liansu
 */
public interface IMesWorkReportService
{
    /**
     * 查询报工记录列表
     */
    public List<MesWorkReport> selectReportList(MesWorkReport report);

    /**
     * 通过报工ID查询报工记录
     */
    public MesWorkReport selectReportById(Long id);

    /**
     * 根据工单ID查询报工记录
     */
    public List<MesWorkReport> selectByWoId(Long woId);

    /**
     * 提交报工（校验工单状态，累加数量）
     */
    public int submitReport(MesWorkReport report);
}
